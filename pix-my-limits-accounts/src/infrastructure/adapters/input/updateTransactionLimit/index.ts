import { handlerPath } from '@libs/handler-resolver';

export default {
  handler: `${handlerPath(__dirname)}/handler.updateTransactionLimit`,
  timeout: 60,
  events: [
    {
      http: {
        method: 'post',
        path: '/job/limits',
      },
    },
  ],
};
