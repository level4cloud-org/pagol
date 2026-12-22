import { handlerPath } from '@libs/handler-resolver';
import schema from './schema';

export default {
  handler: `${handlerPath(__dirname)}/handler.createNightTimeRequest`,
  timeout: 30,
  events: [
    {
      http: {
        method: 'put',
        path: '/limits/period',
        authorizer: {
          arn: 'arn:aws:lambda:${self:provider.region}:${aws:accountId}:function:custom-authorizer-${self:provider.stage}-authenticate',
          identitySource: 'method.request.header.Authorization',
        },
        request: {
          schemas: {
            'application/json': schema,
          },
        },
      },
    },
  ],
};
