import { TransactionLimitsChangeRequestDto } from '@application/dtos/TransactionLimitsChangeRequestDto';
import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import { OwnershipType } from '@application/enums/TransactionLimitsEnum';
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
import { IoCCreateTransactionLimitChangeRequestContainer } from './IoCCreateTransactionLimitChangeRequestContainer';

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

            registerApplicationLogInfo({
              action: LogOperatorActionEnum.TRANSACTION_LIMITS_CHANGE_REQUEST,
              message: JSON.stringify(event.body),
            });

            registerApplicationLogInfo({
              action: LogOperatorActionEnum.TRANSACTION_LIMITS_CHANGE_REQUEST,
              message: JSON.stringify(context),
            });
            segment.addAnnotation('source', 'apiHandler');
            metrics.putMetric('count', 1, Unit.Count);

            const { requestContext, body } = event;
            const {
              ownershipType,
              personType,
              secureContactId,
              authenticate,
              metadata,
              limit,
              periodType,
            } = JSON.parse(body);
            console.log('[HANDLER] validating the request body', body);

            if (!requestContext?.authorizer?.accountId) {
              throw new CustomError(
                'Invalid parameter accountId.',
                HttpCode.BAD_REQUEST,
                'BadRequest',
                HttpErrorKeys.PIX_LIMIT_BAD_REQUEST
              );
            }

            if (
              [
                OwnershipType.SAFE_CONTACTS,
                OwnershipType.OTHER_OWNERSHIP,
              ].includes(ownershipType) &&
              !personType
            ) {
              throw new CustomError(
                'personType is required.',
                HttpCode.BAD_REQUEST,
                'BadRequest',
                HttpErrorKeys.PIX_LIMIT_BAD_REQUEST
              );
            }

            if (
              ownershipType === OwnershipType.SAFE_CONTACTS &&
              !secureContactId
            ) {
              throw new CustomError(
                'Secure Contact id is required.',
                HttpCode.BAD_REQUEST,
                'BadRequest',
                HttpErrorKeys.PIX_LIMIT_BAD_REQUEST
              );
            }
            const createLimitChangeRequestUseCase =
              new IoCCreateTransactionLimitChangeRequestContainer().getCreateTransactionLimitsChangeRequestUseCase();

            const transactionLimitsChangeRequest: TransactionLimitsChangeRequestDto =
              {
                accountId: requestContext?.authorizer?.accountId,
                authenticate,
                paymentAccountId: '',
                deviceId: metadata?.deviceInfo?.deviceId || '',
                requestId: '',
                userId: requestContext?.authorizer?.userId,
                periodType,
                personType,
                limit,
                ownershipType: ownershipType,
                secureContactId: secureContactId,
              };
            await createLimitChangeRequestUseCase.execute(
              transactionLimitsChangeRequest
            );

            return formatJSONResponse({
              statusCode: HttpCode.OK,
              message: 'Transactions Limits Request changed successfully.',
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
                message: 'Error change Transactions Limits Request',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);

export const createLimitChageRequest = middyfy(execute);
