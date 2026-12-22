/* eslint-disable */
import {
  HttpClient,
  HttpClientConfigDefault,
  configureHttpClient,
} from '@pagol/lib-http-node';
import { RequestInitHttpClientInstanceType } from './types/InitHttpClientInstanceType';
import { DefaultRequestHttpClientInstance } from './types/HttpClientInstance';
import { instanceLogger } from '@libs/logger-config';

export class HttpClientInstance {
  private httpClientConfig: HttpClientConfigDefault;

  init(urls: RequestInitHttpClientInstanceType[]): void {
    const domains: any[] = urls.map(({ baseUrl }) => ({
      domain: baseUrl.domain,
      name: baseUrl.name,
      pfxPath: baseUrl.certPfxPath,
    }));

    this.httpClientConfig = {
      domains,
      loggerConsole: true,
      loggerCloudWatch: true,
      sensitiveFields: ['base_experience', 'name', 'back_shiny'],
      enviroment: 'dev',
    };

    configureHttpClient(this.httpClientConfig, instanceLogger);
  }

  async get<T>({
    nameDomain,
    urlPath,
    config,
  }: DefaultRequestHttpClientInstance): Promise<T> {
    const { data } = await HttpClient.get<T>({
      nameDomain,
      path: urlPath,
      config,
    });
    return data;
  }

  async post<T>({
    nameDomain,
    urlPath,
    config,
  }: DefaultRequestHttpClientInstance): Promise<T> {
    const { data } = await HttpClient.post<T>({
      nameDomain,
      path: urlPath,
      config,
    });
    return data;
  }

  async put<T>({
    nameDomain,
    urlPath,
    config,
  }: DefaultRequestHttpClientInstance): Promise<T> {
    const { data } = await HttpClient.put<T>({
      nameDomain,
      path: urlPath,
      config,
    });
    return data;
  }

  async delete<T>({
    nameDomain,
    urlPath,
    config,
  }: DefaultRequestHttpClientInstance): Promise<T> {
    const { data } = await HttpClient.delete<T>({
      nameDomain,
      path: urlPath,
      config,
    });
    return data;
  }
}
