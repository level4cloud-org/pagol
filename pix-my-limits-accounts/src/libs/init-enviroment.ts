import { getSecret } from '@infra/secrets/secret-manager';

type EnvironmentSecrets = { [key: string]: string };

const getFilteredEnvVars = (): string[] => {
  return Object.keys(process.env).filter((envVar) =>
    envVar.endsWith('_SECRETS_MANAGER')
  );
};

const getAllSecrets = async (
  filteredEnvVariables: string[]
): Promise<EnvironmentSecrets> => {
  console.log(
    '[SECRET MANAGER] getAllSecrets Iniciando interações para todas as secrets'
  );
  const environments: EnvironmentSecrets = {};
  for await (const variable of filteredEnvVariables) {
    const environment = variable;
    console.log(`[SECRET MANAGER] Buscando para secret ${variable}`);
    const secrets = await getSecret(process.env[environment]);
    Object.assign(environments, secrets);
  }
  return environments;
};

const loadAllSecretsInEnvs = (secrets: EnvironmentSecrets): void => {
  for (const key in secrets) {
    process.env[key] = secrets[key];
  }
};

export async function initializeEnvs() {
  console.log(
    '[SECRET MANAGER] initializeEnvs retrieving all enviroment variables'
  );
  const filteredEnvVariables = getFilteredEnvVars();
  const allSecrets = await getAllSecrets(filteredEnvVariables);
  loadAllSecretsInEnvs(allSecrets);
  return console.log('[SECRET MANAGER] All enviroment variables loaded.');
}
