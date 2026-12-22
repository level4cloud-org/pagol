import { handlerPath } from '@libs/handler-resolver';

export default {
  handler: `${handlerPath(__dirname)}/handler.createTransactionLimitIndirect`,
  timeout: 60,
  events: [
    {
      http: {
        method: 'post',
        path: '/limits/account/{id}',
      },
    },
  ],
};
