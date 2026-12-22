import { handlerPath } from '@libs/handler-resolver';

export default {
  handler: `${handlerPath(
    __dirname
  )}/handler.createDefaultLimitsForAccountByBackoffice`,
  timeout: 60,
  events: [
    {
      http: {
        method: 'post',
        path: '/backoffice/limits/account/{id}',
      },
    },
  ],
};
