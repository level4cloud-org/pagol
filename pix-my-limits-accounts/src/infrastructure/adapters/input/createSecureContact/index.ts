import { handlerPath } from '@libs/handler-resolver';
import schema from './schema';

// const LAYER_PAGOL_COMMONS =
//   'arn:aws:lambda:us-east-1:262237450766:layer:LayerLibsPagoldev:1';

// const LAYER_PROJECT_NODE_MODULES =
// 'arn:aws:lambda:${self:provider.region}:${aws:accountId}:layer:LayerNdBoilerplateDev:latest';

export default {
  handler: `${handlerPath(__dirname)}/handler.createSecureContact`,
  timeout: 30,
  events: [
    {
      http: {
        method: 'post',
        path: '/secure-contact',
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
