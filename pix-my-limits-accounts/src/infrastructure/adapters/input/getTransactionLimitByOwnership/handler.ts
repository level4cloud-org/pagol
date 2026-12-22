import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import {
  OwnershipType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { PixLimitByOwnershipMapper } from '@infra/adapters/output/pix-limit-mapper';
import { connectionSingleton } from '@infra/db/rds/config';
import { formatJSONResponse } from '@libs/api-gateway';
import { HttpError } from '@libs/constants';
import { CustomError } from '@libs/errors/custom-error';
import { initializeEnvs } from '@libs/init-enviroment';
import { middyfy } from '@libs/lambda';
import {
  registerApplicationLogError,
  registerApplicationLogInfo,
} from '@libs/logger-config';
import { xrayScope } from '@pagol/lib-observability';
import { Unit, metricScope } from 'aws-embedded-metrics';
import {
  APIGatewayProxyEvent,
  APIGatewayProxyResult,
  Context,
} from 'aws-lambda';
import { IoCGetTransactionLimitByOwnershipContainer } from './IoCGetTransactionLimitByOwnershipContainer';

const execute = xrayScope<APIGatewayProxyEvent, APIGatewayProxyResult>(
  (segment) =>
    metricScope(
      (metrics) =>
        async (
          event: APIGatewayProxyEvent,
          context: Context
        ): Promise<APIGatewayProxyResult> => {
          try {
            await initializeEnvs();
            console.log('[DATABASE] Starting connection');
            await connectionSingleton.getDataSource();

            const { ownershipType, personType } = event.queryStringParameters;
            //TODO: add logs to understand this bug https://pagol.atlassian.net/browse/SCD-4283
            console.log(
              'ownershipType, personType ',
              ownershipType,
              personType
            );
            const { requestContext } = event;
            const accountId = requestContext?.authorizer.accountId;
            console.log('accountId', accountId);
            if (!ownershipType && !(ownershipType in OwnershipType)) {
              throw new CustomError(
                'OwnershipType is required',
                HttpCode.UNPROCESSABLE_CONTENT,
                'UnprocessableContent',
                HttpErrorKeys.PIX_LIMIT_OWNERSHIP_TYPE_IS_REQUIRED
              );
            }

            if (!accountId) {
              throw new CustomError(
                'AccountId is required',
                HttpCode.UNPROCESSABLE_CONTENT,
                'UnprocessableContent',
                HttpErrorKeys.PIX_LIMIT_ACCOUNTID_IS_REQUIRED
              );
            }
            if (
              parseInt(ownershipType) === OwnershipType.OTHER_OWNERSHIP &&
              !personType
            ) {
              throw new CustomError(
                'PersonType is required',
                HttpCode.UNPROCESSABLE_CONTENT,
                'UnprocessableContent',
                HttpErrorKeys.PIX_LIMIT_PERSON_TYPE_IS_INVALID
              );
            }
            if (personType && !(personType in PersonType)) {
              throw new CustomError(
                'PersonType invalid',
                HttpCode.UNPROCESSABLE_CONTENT,
                'UnprocessableContent',
                HttpErrorKeys.PIX_LIMIT_PERSON_TYPE_IS_INVALID
              );
            }

            registerApplicationLogInfo({
              action: LogOperatorActionEnum.GET_TRANSACTION_LIMITS_INDIRECT,
              message: 'hello/get starting',
            });
            segment.addAnnotation('source', 'apiHandler');
            metrics.putMetric('count', 1, Unit.Count);

            registerApplicationLogInfo({
              action: LogOperatorActionEnum.GET_TRANSACTION_LIMITS_INDIRECT,
              message: JSON.stringify(event),
            });

            registerApplicationLogInfo({
              action: LogOperatorActionEnum.GET_TRANSACTION_LIMITS_INDIRECT,
              message: JSON.stringify(context),
            });

            const getTransactionLimitByOwnershipUseCase =
              new IoCGetTransactionLimitByOwnershipContainer().getTransactionLimitByOwnershipUseCase();
            const transactions =
              await getTransactionLimitByOwnershipUseCase.execute(
                accountId,
                parseInt(ownershipType),
                parseInt(personType)
              );

            return formatJSONResponse({
              statusCode: HttpCode.OK,
              body: PixLimitByOwnershipMapper(transactions),
            });
          } catch (err) {
            console.log('ERROR: ', err);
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
                message: 'Error change Transactions Limits Request',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);
export const getTransactionLimitIndirectByOwnership = middyfy(execute);
