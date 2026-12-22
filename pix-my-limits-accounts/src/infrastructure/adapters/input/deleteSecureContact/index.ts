import { handlerPath } from '@libs/handler-resolver';

export default {
  handler: `${handlerPath(__dirname)}/handler.deleteSecureContact`,
  timeout: 30,
  events: [
    {
      http: {
        method: 'delete',
        path: '/secure-contact/{id}',
      },
    },
  ],
};
