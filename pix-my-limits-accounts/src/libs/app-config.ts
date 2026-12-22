import {
  AppConfigDataClient,
  BadRequestException,
  GetLatestConfigurationCommand,
  StartConfigurationSessionCommand,
} from '@aws-sdk/client-appconfigdata';

import {
  HttpClientConfigDefault,
  HttpClient,
  configureHttpClient,
} from '@pagol/lib-http-node';
import { instanceLogger, registerApplicationLogByGroup } from './logger-config';

import * as dotenv from 'dotenv';

dotenv.config();
const IS_OFFLINE = process.env.IS_OFFLINE;
const client = new AppConfigDataClient({});
let existingToken: string;
const RECURSIVE_ITERATION_LIMIT_FOR_TOGGLE_ERRORS = 3;

const getToken = async (
  application: string,
  configuration: string,
  environment: string
): Promise<string> => {
  const getSession = new StartConfigurationSessionCommand({
    ApplicationIdentifier: application,
    ConfigurationProfileIdentifier: configuration,
    EnvironmentIdentifier: environment,
  });
  const sessionToken = await client.send(getSession);
  return sessionToken.InitialConfigurationToken || '';
};

const getFlag = async (
  flag: string,
  counter: number,
  application: string,
  configuration: string,
  environment: string
): Promise<boolean> => {
  try {
    if (!existingToken) {
      existingToken = await getToken(application, configuration, environment);
    }

    const command = new GetLatestConfigurationCommand({
      ConfigurationToken: existingToken,
    });

    const response = await client.send(command);

    let flags = {};

    if (response.Configuration) {
      let str = '';
      for (let i = 0; i < response.Configuration.length; i++) {
        str += String.fromCharCode(response.Configuration[i]);
      }
      const allFlag = JSON.parse(str);
      flags = Object.assign({}, allFlag);
    }

    return Boolean(flags[flag].enabled);
  } catch (err) {
    if (
      err instanceof BadRequestException &&
      counter <= RECURSIVE_ITERATION_LIMIT_FOR_TOGGLE_ERRORS
    ) {
      existingToken = await getToken(application, configuration, environment);
      return getFlag(flag, counter++, application, configuration, environment);
    } else {
      throw err;
    }
  }
};

const initHttp = async () => {
  const httpClientConfigDefault: HttpClientConfigDefault = {
    domains: [
      {
        domain: 'http://localhost:2772/applications/',
        name: 'LayerExtensionsAppConfig',
      },
    ],
    isLoggerConsole: false,
    isLoggerCloudWatch: false,
    sensitiveFields: ['base_experience', 'name', 'back_shiny'],
  };
  configureHttpClient(httpClientConfigDefault, instanceLogger);
};

const getFlagByLayerExtension = async (
  flag: string,
  application: string,
  configuration: string,
  environment: string
): Promise<boolean> => {
  try {
    initHttp();
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const config = await HttpClient.get<any>({
      nameDomain: 'LayerExtensionsAppConfig',
      path: `${application}/environments/${environment}/configurations/${configuration}`,
      config: {},
    });

    console.log('[APP CONFIG] Valor da flag desejada: ', flag);
    const flags = config.data;
    console.log('[APP CONFIG] Flags resgatadas da AWS:', flags);
    const response = Boolean(flags[flag].enabled);
    console.log('[APP CONFIG] Valor encontrado: ', response);
    return response;
  } catch (error) {
    await registerApplicationLogByGroup('app-config', 'pix-keys', error);
    return await getFlag(flag, 1, application, configuration, environment);
  }
};

const featureFlag = async (
  flag: string,
  application: string,
  configuration: string,
  environment: string
): Promise<boolean> => {
  try {
    const flagResult = IS_OFFLINE
      ? await getFlag(flag, 1, application, configuration, environment)
      : await getFlagByLayerExtension(
          flag,
          application,
          configuration,
          environment
        );
    return flagResult;
  } catch (error) {
    throw error;
  }
};

export default featureFlag;
