import {
  instanceLogger,
  registerApplicationLogByGroup,
} from '@libs/logger-config';
import {
  HttpClient,
  HttpClientConfigDefault,
  configureHttpClient,
} from '@pagol/lib-http-node';

import {
  SecretsManagerClient,
  GetSecretValueCommand,
} from '@aws-sdk/client-secrets-manager';

import * as dotenv from 'dotenv';

dotenv.config();

const AWS_SECRETS_EXTENTION_HTTP_PORT = 2773;
const AWS_SECRETS_EXTENTION_SERVER_ENDPOINT = `http://localhost:${AWS_SECRETS_EXTENTION_HTTP_PORT}`;
const IS_OFFLINE = process.env.IS_OFFLINE;

const initHttp = async () => {
  const httpClientConfigDefault: HttpClientConfigDefault = {
    domains: [
      {
        domain: AWS_SECRETS_EXTENTION_SERVER_ENDPOINT,
        name: 'LayerExtensionsAppConfig',
      },
    ],
    headersDefault: {
      'X-Aws-Parameters-Secrets-Token': process.env.AWS_SESSION_TOKEN,
    },
    isLoggerConsole: false,
    isLoggerCloudWatch: false,
  };
  configureHttpClient(httpClientConfigDefault, instanceLogger);
};

export async function getSecretSDK<T>(secret: string): Promise<T> {
  console.log(`[SECRET MANAGER SDK] getSecretSDK buscando na AWS de ${secret}`);
  const client = new SecretsManagerClient({ region: 'us-east-1' });

  try {
    const command = new GetSecretValueCommand({
      SecretId: secret,
    });
    const secrets = await client.send(command);
    const parsedSecrets: T = JSON.parse(secrets.SecretString);
    console.log(
      `[SECRET MANAGER SDK] valor resgatado com sucesso de ${secret}`
    );
    return parsedSecrets;
  } catch (error) {
    console.log(
      `[SECRET MANAGER SDK] Erro no getSecretSDK ao buscar valor de ${secret}:`,
      error
    );
    throw new Error(
      `[SECRET MANAGER SDK] Error retrieving secret: ${error.message}`
    );
  }
}

export async function getSecretLayerExtensions<T>(secret: string): Promise<T> {
  console.log(
    '[SECRET MANAGER LAYER EXTENSIONS] getSecretLayerExtensions iniciando busca dos secrets'
  );
  initHttp();

  try {
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    const secrets = await HttpClient.get<any>({
      nameDomain: 'LayerExtensionsAppConfig',
      path: `/secretsmanager/get`,
      config: {
        params: {
          secretId: secret,
        },
      },
    });

    const parsedSecrets: T = JSON.parse(secrets.data.SecretString);
    console.log(
      `[SECRET MANAGER LAYER EXTENSIONS] valor resgatado com sucesso de ${secret}`
    );
    return parsedSecrets;
  } catch (error) {
    console.log(
      `[SECRET MANAGER LAYER EXTENSIONS] Erro ao buscar valor de ${secret}:`,
      error
    );
    await registerApplicationLogByGroup('secretsmanager', 'pix-keys', error);
    return await getSecretSDK(secret);
  }
}

export async function getSecret<T>(secret: string): Promise<T> {
  try {
    return IS_OFFLINE
      ? await getSecretSDK(secret)
      : await getSecretLayerExtensions(secret);
  } catch (error) {
    throw new Error(
      `[SECRET MANAGER] Error retrieving secret: ${error.message}`
    );
  }
}
