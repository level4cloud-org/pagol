/* eslint-disable */
import middy from '@middy/core';
import inputOutputLogger from '@middy/input-output-logger';

export const middyfy = (handler) => {
  return middy(handler).use(inputOutputLogger());
};
