import { formatJSONResponse } from '@libs/api-gateway';
import { middyfy } from '@libs/lambda';
// import { registerApplicationLogByGroup } from '@libs/logger-config';

import { xrayScope } from '@pagol/lib-observability';
import { metricScope, Unit } from 'aws-embedded-metrics';
import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
// import { LogOperatorActionEnum } from 'src/application/enums/LogOperatorEnum';

import { AccountTypeEnum } from 'src/application/enums/AccountTypeEnum';
import { SafeContactsStatusEnum } from 'src/application/enums/SafeContactsStatusEnum';
import {
  HttpCode,
  HttpErrorKeys,
} from '../../../../application/enums/HTTPCodeEnum';
import { HttpError } from '../../../../libs/constants';
import { CustomError } from '../../../../libs/errors/custom-error';
import { initializeEnvs } from '../../../../libs/init-enviroment';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../../../db/rds/config';
import { IoCCGetByIdSecureContactContainer } from './IoCCGetByIdSecureContactContainer';
import { IoCCGetByKeySettingContainer } from './IoCCGetByKeySettingContainer';
import { IoCCGetNightTimeContainer } from './IoCCGetNightTimeContainer';
import { IoCCGetTransactionSecureContactContainer } from './IoCCGetTransactionSecureContactContainer';

const execute = xrayScope<APIGatewayProxyEvent, APIGatewayProxyResult>(
  (segment) =>
    metricScope(
      (metrics) =>
        async (event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> => {
          await initializeEnvs();

          console.log('[DATABASE] Starting connection');
          await connectionSingleton.getDataSource();

          segment.addAnnotation('source', 'apiHandler');
          metrics.putMetric('count', 1, Unit.Count);
          const { id } = event.pathParameters;
          // registerApplicationLogByGroup('test7', 'application', {
          //   action: LogOperatorActionEnum.TESTE,
          //   message: body,
          // });

          const { requestContext } = event;
          const accountId = requestContext?.authorizer.accountId;
          if (!accountId) {
            throw new CustomError(
              'Invalid parameter accountId.',
              HttpCode.BAD_REQUEST,
              'BadRequest',
              HttpErrorKeys.SECURE_CONTACT_INVALID_ACCOUNT_ID
            );
          }

          try {
            const getById =
              new IoCCGetByIdSecureContactContainer().getByIdSecureContactUseCase();
            const getSettings =
              new IoCCGetByKeySettingContainer().getByKeySettingUseCase();
            const getBalance =
              new IoCCGetTransactionSecureContactContainer().getBalanceManagerUseCase();
            const filterDate = new Date();
            filterDate.setDate(
              filterDate.getDate() -
                parseInt(process.env.SECURE_CONTACT_MINIMAL_DAYS)
            );
            const SecureContact = await getById.execute(id);
            if (!SecureContact) {
              throw new CustomError(
                'Secure contact not found',
                HttpCode.NOT_FOUND,
                HttpErrorKeys.SECURE_CONTACT_NOT_FOUND
              );
            }
            let keysToSearch = 'TRANSACTION_CONTACT_PF';
            SecureContact.accountType = AccountTypeEnum.PERSON;

            if (SecureContact && SecureContact.taxIdentifier.length > 11) {
              keysToSearch = 'TRANSACTION_CONTACT_PJ';
              SecureContact.accountType = AccountTypeEnum.LEGAL;
            }
            const Settings = await getSettings.execute(keysToSearch);
            if (SecureContact) {
              const Balance = await getBalance.execute(
                SecureContact.id,
                SecureContact.accountType
              );
              let balanceDayAnalysis = false,
                balanceNightAnalysis = false,
                dayLimit = 0,
                nightLimit = 0;
              if (Balance.length > 0) {
                balanceDayAnalysis = Balance.find((b) => b.periodType === 1)
                  ? Balance.find((b) => b.periodType === 1).analysis
                  : false;
                balanceNightAnalysis = Balance.find((b) => b.periodType === 2)
                  ? Balance.find((b) => b.periodType === 2).analysis
                  : false;
                dayLimit = Balance.find((b) => b.periodType === 1)
                  ? balanceDayAnalysis
                    ? Balance.find((b) => b.periodType === 1).limitAnalysis
                    : Balance.find((b) => b.periodType === 1).limit
                  : 0;
                nightLimit = Balance.find((b) => b.periodType === 2)
                  ? balanceNightAnalysis
                    ? Balance.find((b) => b.periodType === 2).limitAnalysis
                    : Balance.find((b) => b.periodType === 2).limit
                  : 0;
              }

              SecureContact.status =
                SecureContact.createdAt <= filterDate
                  ? SafeContactsStatusEnum.APPROVED
                  : SafeContactsStatusEnum.PENDING;
              SecureContact.limits = {
                daily: {
                  isUnderAnalysis: balanceDayAnalysis,
                  available: Number(
                    Settings.find((s) => s.key.includes('DAY_VALUE')).value
                  ),
                  current: dayLimit,
                  max: Number(
                    Settings.find((s) => s.key.includes('DAY_LIMIT')).value
                  ),
                },
                nightly: {
                  isUnderAnalysis: balanceNightAnalysis,
                  available: Number(
                    Settings.find((s) => s.key.includes('NIGHT_VALUE')).value
                  ),
                  current: nightLimit,
                  max: Number(
                    Settings.find((s) => s.key.includes('NIGHT_LIMIT')).value
                  ),
                },
              };
            }

            const getNightTime =
              new IoCCGetNightTimeContainer().getNightTimeUseCase();

            const nightTimeData = await getNightTime.execute(accountId);
            Object.assign(SecureContact, {
              nightlyTimeType: nightTimeData.period,
            });

            return formatJSONResponse({
              statusCode: 200,
              message: SecureContact,
            });
          } catch (err) {
            if (err instanceof CustomError) {
              return {
                statusCode: err.statusCode,
                body: JSON.stringify({
                  error: HttpError[err.statusCode],
                  message: err.message,
                  errorCode: HttpErrorKeys[err.key],
                }),
              };
            }
            registerApplicationLogError(err);
            return {
              statusCode: HttpCode.INTERNAL_SERVER_ERROR,
              body: JSON.stringify({
                error: HttpError[HttpCode.INTERNAL_SERVER_ERROR],
                message: 'Error when getting the secure contact',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);

export const getSecureContact = middyfy(execute);
