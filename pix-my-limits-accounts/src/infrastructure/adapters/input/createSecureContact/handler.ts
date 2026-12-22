import { formatJSONResponse } from '@libs/api-gateway';
import { middyfy } from '@libs/lambda';
import {
  registerApplicationLogByGroup,
  registerApplicationLogError,
} from '@libs/logger-config';

import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { CustomError } from '@libs/errors/custom-error';
import { xrayScope } from '@pagol/lib-observability';
import { Unit, metricScope } from 'aws-embedded-metrics';
import { APIGatewayProxyEvent, APIGatewayProxyResult } from 'aws-lambda';
import { LogOperatorActionEnum } from 'src/application/enums/LogOperatorEnum';
import { SafeContactsStatusEnum } from 'src/application/enums/SafeContactsStatusEnum';
import { SecureContact } from 'src/domain/entities/SecureContact';
import { HttpError } from '../../../../libs/constants';
import { initializeEnvs } from '../../../../libs/init-enviroment';
import { connectionSingleton } from '../../../db/rds/config';
import { IoCCreateSecureContactContainer } from './IoCCreateSecureContainer';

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
            const body = event.body;
            const { requestContext } = event;
            const accountId = requestContext?.authorizer?.accountId;

            if (!accountId) {
              throw new CustomError(
                'Invalid parameter accountId.',
                HttpCode.BAD_REQUEST,
                'BadRequest',
                HttpErrorKeys.SECURE_CONTACT_INVALID_ACCOUNT_ID
              );
            }
            await registerApplicationLogByGroup('test7', 'application', {
              action: LogOperatorActionEnum.TESTE,
              message: body,
            });

            const secureContact = JSON.parse(event.body);
            secureContact.accountId = accountId;
            secureContact.status = SafeContactsStatusEnum.PENDING;
            const createLogUseCase =
              new IoCCreateSecureContactContainer().createSecureContactManagerUseCase();
            const data = await createLogUseCase.execute(
              secureContact as SecureContact
            );

            return formatJSONResponse({
              statusCode: 201,
              message: data,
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
                message: 'Error when creating to delete secure contact',
                errorCode: HttpErrorKeys.PIX_LIMIT_INTERNAL_SERVER_ERROR,
              }),
            };
          }
        }
    )
);

export const createSecureContact = middyfy(execute);
