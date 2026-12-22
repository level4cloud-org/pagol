import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import { NightlyTimeType } from '@application/enums/TransactionLimitsEnum';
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
import { connectionSingleton } from '../../../db/rds/config';
import { IoCCreateLogContainer } from './IoCCCreateLogContainer';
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
              action: LogOperatorActionEnum.NIGHT_TIME_PERIOD,
              message: JSON.stringify(event.body),
            });
            registerApplicationLogInfo({
              action: LogOperatorActionEnum.NIGHT_TIME_PERIOD,
              message: JSON.stringify(context),
            });
            segment.addAnnotation('source', 'apiHandler');
            metrics.putMetric('count', 1, Unit.Count);

            const { requestContext, body } = event;
            const { authenticate, metadata, period } = JSON.parse(body);
            const accountId = requestContext?.authorizer?.accountId;
            const paymentAccountId =
              requestContext?.authorizer?.paymentAccountId || '';

            console.log('[HANDLER] validating the request body', body);

            if (!(period in NightlyTimeType)) {
              throw new CustomError(
                'The value of the period parameter is invalid must be 1 or 2.',
                HttpCode.BAD_REQUEST,
                'BadRequest',
                HttpErrorKeys.PIX_LIMIT_INVALID_PARAMETER_PERIOD
              );
            }
            if (!accountId) {
              throw new CustomError(
                'AccoutId is required',
                HttpCode.BAD_REQUEST,
                'BadRequest',
                HttpErrorKeys.PIX_LIMIT_ACCOUNTID_IS_REQUIRED
              );
            }
            const createNightTimeRequestUseCase =
              new IoCCreateLogContainer().getCreateNightTimeRequestUseCase();
            await createNightTimeRequestUseCase.execute({
              accountId,
              authenticate,
              paymentAccountId,
              period,
              deviceId: metadata?.deviceInfo?.deviceId || '',
              requestId: '',
              userId: requestContext?.authorizer?.userId,
            });
            return formatJSONResponse({
              statusCode: HttpCode.OK,
              message: 'Night Time Request changed successfully.',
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
                message: 'Error change Night Time Request',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);
export const createNightTimeRequest = middyfy(execute);
