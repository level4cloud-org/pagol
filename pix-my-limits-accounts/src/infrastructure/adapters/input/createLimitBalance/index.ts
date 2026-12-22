import { handlerPath } from '@libs/handler-resolver';
import schema from './schema';

export default {
  handler: `${handlerPath(__dirname)}/handler.createTransactionLimitBalance`,
  timeout: 30,
  events: [
    {
      http: {
        method: 'post',
        path: '/limits/cashout',
        request: {
          schemas: {
            'application/json': schema,
          },
        },
      },
    },
  ],
};
