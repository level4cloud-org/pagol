import { formatJSONResponse } from '@libs/api-gateway';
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
import { LogOperatorActionEnum } from 'src/application/enums/LogOperatorEnum';
import {
  HttpCode,
  HttpErrorKeys,
} from '../../../../application/enums/HTTPCodeEnum';
import { TransactionLimitsBalanceDto } from '../../../../domain/entities/TransactionLimitsBalance';
import { HttpError } from '../../../../libs/constants';
import { CustomError } from '../../../../libs/errors/custom-error';
import { IoCCreateTransactionLimitBalanceContainer } from './IoCCreateTransactionLimitBalanceContainer';

const execute = xrayScope<APIGatewayProxyEvent, APIGatewayProxyResult>(
  (segment) =>
    metricScope(
      (metrics) =>
        async (
          event: APIGatewayProxyEvent,
          context: Context
        ): Promise<APIGatewayProxyResult> => {
          await initializeEnvs();

          registerApplicationLogInfo({
            action: LogOperatorActionEnum.CREATE_TRANSACTION_LIMITS_BALANCE,
            message: JSON.stringify(event.body),
          });

          registerApplicationLogInfo({
            action: LogOperatorActionEnum.CREATE_TRANSACTION_LIMITS_BALANCE,
            message: JSON.stringify(context),
          });
          segment.addAnnotation('source', 'apiHandler');
          metrics.putMetric('count', 1, Unit.Count);

          const transactionLimitsBalance = JSON.parse(
            event.body
          ) as unknown as TransactionLimitsBalanceDto;

          const { requestContext } = event;
          transactionLimitsBalance.accountId =
            requestContext?.authorizer.accountId;
          if (!transactionLimitsBalance.accountId) {
            throw new CustomError(
              'Invalid parameter accountId.',
              HttpCode.BAD_REQUEST,
              'BadRequest',
              HttpErrorKeys.PIX_LIMIT_INVALID_PARAMETER_ACCOUNTID
            );
          }
          const createTransactionLimitBalanceUseCase =
            new IoCCreateTransactionLimitBalanceContainer().getCreateTransactionLimitsBalanceUseCase();

          try {
            await createTransactionLimitBalanceUseCase.execute(
              transactionLimitsBalance as unknown as TransactionLimitsBalanceDto
            );

            return formatJSONResponse({
              statusCode: HttpCode.OK,
              message: 'Transactions Limits balance changed successfully.',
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
            return formatJSONResponse({
              statusCode: HttpCode.INTERNAL_SERVER_ERROR,
              body: JSON.stringify({
                error: HttpError[HttpCode.INTERNAL_SERVER_ERROR],
                message: 'Error change Transactions Limits Request',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            });
          }
        }
    )
);

export const createTransactionLimitBalance = middyfy(execute);
