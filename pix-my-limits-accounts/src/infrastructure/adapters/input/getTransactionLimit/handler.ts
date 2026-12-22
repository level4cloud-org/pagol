import { formatJSONResponse } from '@libs/api-gateway';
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
import { HttpError } from '../../../../libs/constants';
import { CustomError } from '../../../../libs/errors/custom-error';
import { initializeEnvs } from '../../../../libs/init-enviroment';
import { connectionSingleton } from '../../../db/rds/config';
import { PixLimitMapper } from '../../output/pix-limit-mapper';
import { IoCGetTransactionLimitContainer } from './IoCGetTransactionLimitContainer';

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

            const { requestContext } = event;
            const accountId = requestContext?.authorizer.accountId;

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

            const getTransactionLimitUseCase =
              new IoCGetTransactionLimitContainer().getTransactionLimitUseCase();
            const transactions =
              await getTransactionLimitUseCase.execute(accountId);

            return formatJSONResponse({
              statusCode: HttpCode.OK,
              body: PixLimitMapper(transactions),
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
export const getTransactionLimitIndirect = middyfy(execute);
