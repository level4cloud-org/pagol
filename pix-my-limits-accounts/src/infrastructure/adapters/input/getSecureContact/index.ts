import { handlerPath } from '@libs/handler-resolver';

export default {
  handler: `${handlerPath(__dirname)}/handler.getSecureContact`,
  timeout: 30,
  events: [
    {
      http: {
        method: 'get',
        path: '/secure-contact/{id}',
        authorizer: {
          arn: 'arn:aws:lambda:${self:provider.region}:${aws:accountId}:function:custom-authorizer-${self:provider.stage}-authenticate',
          identitySource: 'method.request.header.Authorization',
        },
      },
    },
  ],
};
