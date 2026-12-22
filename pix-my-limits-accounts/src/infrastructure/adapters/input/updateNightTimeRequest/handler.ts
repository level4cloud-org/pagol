import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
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
import { HttpError } from '../../../../libs/constants';
import { CustomError } from '../../../../libs/errors/custom-error';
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
              action: LogOperatorActionEnum.NIGHT_TIME_PERIOD_JOB,
              message: event.body,
            });
            segment.addAnnotation('source', 'apiHandler');
            metrics.putMetric('count', 1, Unit.Count);
            registerApplicationLogInfo({
              action: LogOperatorActionEnum.NIGHT_TIME_PERIOD_JOB,
              message: JSON.stringify(context),
            });
            const updateNightTimeRequestUseCase =
              new IoCCreateLogContainer().getUpdateNightTimeRequestUseCase();
            const { limit } = event.queryStringParameters;

            await updateNightTimeRequestUseCase.execute(Number(limit));
            return formatJSONResponse({
              statusCode: HttpCode.OK,
              message: 'Limit changed request successfully.',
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
                message: 'Error update Night Time Request',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);

export const updateNightTimeRequest = middyfy(execute);
