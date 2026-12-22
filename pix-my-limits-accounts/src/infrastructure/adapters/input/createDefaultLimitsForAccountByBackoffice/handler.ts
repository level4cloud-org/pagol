import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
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
import { IoCCreateDefaultLimitsForAccountByBackofficeContainer } from './IoCCreateDefaultLimitsForAccountByBackofficeContainer';
const execute = xrayScope<APIGatewayProxyEvent, APIGatewayProxyResult>(
  (segment) =>
    metricScope(
      (metrics) =>
        async (
          event: APIGatewayProxyEvent,
          context: Context
        ): Promise<APIGatewayProxyResult> => {
          const logAction = LogOperatorActionEnum.NIGHT_TIME_PERIOD;

          console.log(
            '[SECRET MANAGER] Starting secret manager on createDefaultLimitsForAccountByBackoffice.'
          );
          await initializeEnvs();

          console.log('[DATABASE] Starting connection');
          const dataSource = await connectionSingleton.getDataSource();
          const queryRunner = dataSource.manager.connection.createQueryRunner();

          try {
            const container =
              new IoCCreateDefaultLimitsForAccountByBackofficeContainer();
            const toggle = container.getFeatureToggleSingleton();
            await toggle.checkIfPixIsBlocked();

            const { pathParameters } = event;
            const accountId = pathParameters.id;

            registerApplicationLogInfo({
              message:
                'Initiating the createTransactionLimitIndirectUseCase use case actions',
              action: logAction,
              logData: { body: event.body, context },
            });

            segment.addAnnotation('source', 'apiHandler');
            metrics.putMetric('count', 1, Unit.Count);

            await queryRunner.startTransaction();

            const createTransactionLimitIndirectUseCase =
              container.getCreateTransactionLimitsIndirectUseCaseSingleton();

            await createTransactionLimitIndirectUseCase.execute({ accountId });

            await queryRunner.commitTransaction();

            return formatJSONResponse({
              statusCode: HttpCode.OK,
              message: 'Create transaction limits.',
            });
          } catch (err) {
            await queryRunner.rollbackTransaction();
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
                message: 'Error create transaction limits',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          } finally {
            await queryRunner.release();
          }
        }
    )
);
export const createDefaultLimitsForAccountByBackoffice = middyfy(execute);
