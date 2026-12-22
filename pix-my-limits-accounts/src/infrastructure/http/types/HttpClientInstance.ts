import { HttpRequestConfig } from '@pagol/lib-http-node';

export type DefaultRequestHttpClientInstance = {
  nameDomain: string;
  urlPath: string;
  config: HttpRequestConfig;
};
