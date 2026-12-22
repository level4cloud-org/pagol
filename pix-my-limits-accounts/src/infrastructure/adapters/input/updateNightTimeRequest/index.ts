import { handlerPath } from '@libs/handler-resolver';
export default {
  handler: `${handlerPath(__dirname)}/handler.updateNightTimeRequest`,
  timeout: 60,
  events: [
    {
      http: {
        method: 'post',
        path: '/limits/period/change',
      },
    },
  ],
};
