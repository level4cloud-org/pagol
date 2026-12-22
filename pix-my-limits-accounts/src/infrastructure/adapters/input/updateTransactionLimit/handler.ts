import type { ValidatedEventAPIGatewayProxyEvent } from '@libs/api-gateway';
import { formatJSONResponse } from '@libs/api-gateway';
import { middyfy } from '@libs/lambda';

import {
  HttpCode,
  HttpErrorKeys,
} from '../../../../application/enums/HTTPCodeEnum';
import { HttpError } from '../../../../libs/constants';
import { CustomError } from '../../../../libs/errors/custom-error';
import { initializeEnvs } from '../../../../libs/init-enviroment';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../../../db/rds/config';
import { IoCUpdateTransactionLimitContainer } from './IoCUpdateTransactionLimitContainer';
import schema from './schema';

const execute: ValidatedEventAPIGatewayProxyEvent<typeof schema> = async (
  event
) => {
  try {
    const limit = Number(event.queryStringParameters.limit);
    await initializeEnvs();
    console.log('[DATABASE] Starting connection');
    await connectionSingleton.getDataSource();
    const updateTransactionLimitsChangeRequestUseCase =
      new IoCUpdateTransactionLimitContainer().getUpdateTransactionLimitsChangeRequestUseCase();

    await updateTransactionLimitsChangeRequestUseCase.execute(limit);

    return formatJSONResponse({
      statusCode: HttpCode.OK,
      message: 'Transaction Limit updated successfully.',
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
};

export const updateTransactionLimit = middyfy(execute);
