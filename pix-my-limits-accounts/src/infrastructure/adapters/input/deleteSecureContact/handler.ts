import { formatJSONResponse } from '@libs/api-gateway';
import { middyfy } from '@libs/lambda';
// import { registerApplicationLogByGroup } from '@libs/logger-config';

import { xrayScope } from '@pagol/lib-observability';
import { metricScope, Unit } from 'aws-embedded-metrics';
import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
// import { LogOperatorActionEnum } from 'src/application/enums/LogOperatorEnum';
import {
  HttpCode,
  HttpErrorKeys,
} from '../../../../application/enums/HTTPCodeEnum';
import { HttpError } from '../../../../libs/constants';
import { CustomError } from '../../../../libs/errors/custom-error';
import { initializeEnvs } from '../../../../libs/init-enviroment';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../../../db/rds/config';
import { IoCCDeleteSecureContactContainer } from './IoCCDeleteSecureContactContainer';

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
            const { id } = event.pathParameters;

            const deleteOperation =
              new IoCCDeleteSecureContactContainer().deleteSecureContactUseCase();

            const SecureContact = await deleteOperation.execute(id);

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
                message: 'Error when trying to delete secure contact',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);

export const deleteSecureContact = middyfy(execute);
