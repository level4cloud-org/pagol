import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import {
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { CustomError } from '@libs/errors/custom-error';
import { xrayScope } from '@pagol/lib-observability';
import { Unit, metricScope } from 'aws-embedded-metrics';
import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { AccountTypeEnum } from 'src/application/enums/AccountTypeEnum';
import { SafeContactsStatusEnum } from '../../../../application/enums/SafeContactsStatusEnum';
import { TransactionLimtsBalanceSecureContact } from '../../../../domain/entities/TransactionLimtsBalanceSecureContact';
import { formatJSONResponse } from '../../../../libs/api-gateway';
import { HttpError } from '../../../../libs/constants';
import { initializeEnvs } from '../../../../libs/init-enviroment';
import { middyfy } from '../../../../libs/lambda';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../../../db/rds/config';
import { IoCCGetByKeySettingContainer } from '../getSecureContact/IoCCGetByKeySettingContainer';
import { IoCCGetAllSecureContactContainer } from './IoCCGetAllSecureContactContainer';
import { IoCCGetAllTransactionSecureContactContainer } from './IoCCGetAllTransactionSecureContactContainer';

const execute = xrayScope<APIGatewayProxyEvent, APIGatewayProxyResult>(
  (segment) =>
    metricScope(
      (metrics) =>
        async (event: APIGatewayProxyEvent): Promise<APIGatewayProxyResult> => {
          try {
            await initializeEnvs();

            console.log('[DATABASE] Starting connection');
            await connectionSingleton.getDataSource();

            segment.addAnnotation('source', 'apiHandler');
            metrics.putMetric('count', 1, Unit.Count);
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
            const getAll =
              new IoCCGetAllSecureContactContainer().getAllSecureContactUseCase();
            const filterDate = new Date();
            filterDate.setDate(
              filterDate.getDate() -
                parseInt(process.env.SECURE_CONTACT_MINIMAL_DAYS)
            );
            const getSettings =
              new IoCCGetByKeySettingContainer().getByKeySettingUseCase();

            const SecureContact = await getAll.execute(accountId);
            let keysToSearch = 'TRANSACTION_CONTACT_PF';

            if (SecureContact.length === 0) {
              return formatJSONResponse({
                statusCode: 200,
                message: [],
              });
            }

            const Settings = await getSettings.execute(keysToSearch);
            const settingsMap: Record<string, number> = {};
            for (const key of Settings) {
              settingsMap[key.key] = Number(key.value);
            }

            const getBalance =
              new IoCCGetAllTransactionSecureContactContainer().getBalanceManagerUseCase();
            const secureContactIds = SecureContact.map((s) => s.id);
            const personTypes = SecureContact.map((s) =>
              s.taxIdentifier.length > 11
                ? AccountTypeEnum.LEGAL
                : AccountTypeEnum.PERSON
            );
            const Balance = await getBalance.execute(
              secureContactIds,
              personTypes
            );
            const balanceMap: Record<
              string,
              TransactionLimtsBalanceSecureContact
            > = {};
            for (const balance of Balance) {
              const item = {};
              item[balance.periodType] = { ...balance };
              balanceMap[balance.secureContactId] = {
                ...item,
                ...balanceMap[balance.secureContactId],
              };
            }

            SecureContact.map(async (contact) => {
              contact.accountType = AccountTypeEnum.PERSON;

              if (contact && contact.taxIdentifier.length > 11) {
                keysToSearch = 'TRANSACTION_CONTACT_PJ';
                contact.accountType = AccountTypeEnum.LEGAL;
              }

              contact.status =
                contact.createdAt <= filterDate
                  ? SafeContactsStatusEnum.APPROVED
                  : SafeContactsStatusEnum.PENDING;

              let balanceDayAnalysis = false,
                balanceNightAnalysis = false,
                dayLimit = 0,
                nightLimit = 0;

              if (balanceMap[contact.id]) {
                balanceDayAnalysis =
                  balanceMap[contact.id][PeriodType.DAILY].analysis;
                dayLimit = balanceMap[contact.id][PeriodType.DAILY].limit;
                balanceNightAnalysis =
                  balanceMap[contact.id][PeriodType.NIGHTLY].analysis;
                nightLimit = balanceMap[contact.id][PeriodType.NIGHTLY].limit;
              }

              const personType =
                contact.taxIdentifier.length > 11
                  ? PersonType.LEGAL
                  : PersonType.PERSON;
              return (contact.limits = {
                daily: {
                  isUnderAnalysis: balanceDayAnalysis,
                  available:
                    personType === 1
                      ? settingsMap.TRANSACTION_CONTACT_PF_DAY_VALUE
                      : settingsMap.TRANSACTION_CONTACT_PJ_DAY_VALUE,
                  current: dayLimit,
                  max:
                    personType === 1
                      ? settingsMap.TRANSACTION_CONTACT_PF_DAY_LIMIT
                      : settingsMap.TRANSACTION_CONTACT_PJ_DAY_LIMIT,
                },
                nightly: {
                  isUnderAnalysis: balanceNightAnalysis,
                  available:
                    personType === 1
                      ? settingsMap.TRANSACTION_CONTACT_PF_NIGHT_VALUE
                      : settingsMap.TRANSACTION_CONTACT_PJ_NIGHT_VALUE,
                  current: nightLimit,
                  max:
                    personType === 1
                      ? settingsMap.TRANSACTION_CONTACT_PF_NIGHT_LIMIT
                      : settingsMap.TRANSACTION_CONTACT_PJ_NIGHT_LIMIT,
                },
              });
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
                message: 'Error when getting all secure contacts',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);

export const getAllSecureContact = middyfy(execute);
