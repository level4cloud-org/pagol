/* eslint-disable @typescript-eslint/no-explicit-any */
import type { AWS } from '@serverless/typescript';
import * as dotenv from 'dotenv';

dotenv.config();

import createDefaultLimitsForAccountByBackoffice from '@infra/adapters/input/createDefaultLimitsForAccountByBackoffice';
import deleteSecureContact from 'src/infrastructure/adapters/input/deleteSecureContact';
import getAllSecureContact from 'src/infrastructure/adapters/input/getAllSecureContact';
import getSecureContact from 'src/infrastructure/adapters/input/getSecureContact';
import createLimitChageRequest from './src/infrastructure/adapters/input/createLimitChageRequest';
import createNightTimeRequest from './src/infrastructure/adapters/input/createNightTimeRequest';
import createSecureContact from './src/infrastructure/adapters/input/createSecureContact';
import createTransactionLimitIndirect from './src/infrastructure/adapters/input/createTransactionLimitIndirect';
import getTransactionLimitIndirect from './src/infrastructure/adapters/input/getTransactionLimit';
import getTransactionLimitIndirectByOwnership from './src/infrastructure/adapters/input/getTransactionLimitByOwnership';
import updateNightTimeRequest from './src/infrastructure/adapters/input/updateNightTimeRequest';
import updateTransactionLimit from './src/infrastructure/adapters/input/updateTransactionLimit';

const ENVIRONMENT = process.env.STAGE;
const IS_OFFLINE = process.env.IS_OFFLINE;
console.log(`NODE_ENV : ${process.env.NODE_ENV}`);
console.log(`ENVIRONMENT : ${ENVIRONMENT}`);
console.log(`IS_OFFLINE : ${IS_OFFLINE}`);

const layerPagolCommonsVersion = process.env.LAYER_PAGOL_COMMONS_VERSION;

console.log(`layerPagolCommonsVersion: ${layerPagolCommonsVersion}`);

const LAYER_PAGOL_COMMONS =
  'arn:aws:lambda:us-east-1:839318532592:layer:LayerLibsPagol:' +
  layerPagolCommonsVersion;

const CUSTOM_AUTHORIZER_APP =
  'arn:aws:lambda:${self:provider.region}:${aws:accountId}:function:custom-authorizer-${self:provider.stage}-authenticate';

const CUSTOM_AUTHORIZER_BACKOFFICE =
  'arn:aws:lambda:${self:provider.region}:${aws:accountId}:function:custom-authorizer-${self:provider.stage}-backofficeAuthorizer';

const LAYER_EXTENSION_APP_CONFIG =
  'arn:aws:lambda:us-east-1:027255383542:layer:AWS-AppConfig-Extension:113';

const LAYER_EXTENSION_SECRET_MANAGER =
  'arn:aws:lambda:us-east-1:177933569100:layer:AWS-Parameters-and-Secrets-Lambda-Extension:4';
const LAYER_NODE_MODULES_CF = 'LayerPixMyLimitsNodeModulesLambdaLayer';

type InputPrepare = {
  func: any;
  authorizer: boolean;
  project: 'APP' | 'BACKOFFICE';
};
const customAuthorizer = {
  APP: CUSTOM_AUTHORIZER_APP,
  BACKOFFICE: CUSTOM_AUTHORIZER_BACKOFFICE,
};
const localAuthorizer = {
  APP: 'mylocalAppAuthProxyFn',
  BACKOFFICE: 'mylocalBackofficeAuthProxyFn',
};
const prepare = (items: InputPrepare[]) => {
  for (const item of items) {
    if (item.func.layers === undefined) {
      item.func.layers = [];
    }
    item.func.layers.push({ Ref: LAYER_NODE_MODULES_CF });
    item.func.layers.push(LAYER_PAGOL_COMMONS);
    item.func.layers.push(LAYER_EXTENSION_APP_CONFIG);
    item.func.layers.push(LAYER_EXTENSION_SECRET_MANAGER);

    if (ENVIRONMENT === 'prd' || ENVIRONMENT === 'hml') {
      item.func.events = [];
    } else if (ENVIRONMENT === 'dev' && item.authorizer === true) {
      if (
        item.func.events &&
        item.func.events[0] &&
        item.func.events[0].http !== undefined
      ) {
        if (process.env.IS_OFFLINE === 'true') {
          item.func.events[0].http.localAuthorizer = {
            name: localAuthorizer[item.project],
            type: 'request',
          };
        } else {
          item.func.events[0].http.authorizer = customAuthorizer[item.project];
        }
      } else {
      }
    }
  }
};

const configureLayersAndCustomAuthorizer = () => {
  prepare([
    { func: createLimitChageRequest, authorizer: true, project: 'APP' },
    { func: createTransactionLimitIndirect, authorizer: false, project: 'APP' },
    { func: updateTransactionLimit, authorizer: false, project: 'APP' },
    { func: getTransactionLimitIndirect, authorizer: true, project: 'APP' },
    {
      func: getTransactionLimitIndirectByOwnership,
      authorizer: true,
      project: 'APP',
    },
    { func: createNightTimeRequest, authorizer: true, project: 'APP' },
    { func: updateNightTimeRequest, authorizer: false, project: 'APP' },
    { func: getAllSecureContact, authorizer: true, project: 'APP' },
    { func: createSecureContact, authorizer: true, project: 'APP' },
    { func: getSecureContact, authorizer: true, project: 'APP' },
    { func: deleteSecureContact, authorizer: true, project: 'APP' },
    {
      func: createDefaultLimitsForAccountByBackoffice,
      authorizer: true,
      project: 'BACKOFFICE',
    },
  ]);
};

configureLayersAndCustomAuthorizer();

const serverlessConfiguration: AWS = {
  service: 'pix-my-limits',
  frameworkVersion: '3',
  useDotenv: true,
  plugins: [
    'serverless-plugin-utils',
    'serverless-esbuild',
    'serverless-domain-manager',
    'serverless-plugin-scripts',
    'serverless-offline-local-authorizers-plugin',
    'serverless-offline',
  ],
  provider: {
    name: 'aws',
    runtime: 'nodejs18.x',
    region: 'us-east-1',
    apiGateway: {
      minimumCompressionSize: 1024,
      shouldStartNameWithService: true,
    },
    stage: "${opt:stage, 'dev'}",
    deploymentBucket: {
      name: 'pagol-lambdas-serverless-${self:provider.stage}',
    },
    timeout: 30,
    memorySize: 256,
    iam: {
      role: {
        statements: [
          {
            Effect: 'Allow',
            Action: ['rds-db:connect'],
            Resource: '${self:custom.proxyARN.${sls:stage}}',
          },
          {
            Effect: 'Allow',
            Action: ['secretsmanager:GetSecretValue'],
            Resource: '*',
          },
          {
            Effect: 'Allow',
            Action: [
              'ec2:CreateNetworkInterface',
              'ec2:DescribeNetworkInterfaces',
              'ec2:DeleteNetworkInterface',
            ],
            Resource: '*',
          },
          {
            Effect: 'Allow',
            Action: [
              'appconfig:StartConfigurationSession',
              'appconfig:GetLatestConfiguration',
            ],
            Resource: '*',
          },
          {
            Effect: 'Allow',
            Action: [
              'kms:Decrypt',
              'kms:Encrypt',
              'kms:ReEncryptTo',
              'kms:GenerateDataKey',
              'kms:DescribeKey',
            ],
            Resource: '*',
          },
          {
            Effect: 'Allow',
            Action: [
              'xray:PutTraceSegments',
              'xray:PutTelemetryRecords',
              'xray:GetSamplingRules',
              'xray:GetSamplingTargets',
              'xray:GetSamplingStatisticSummaries',
            ],
            Resource: ['*'],
          },
          {
            Effect: 'Allow',
            Action: [
              'logs:CreateLogGroup',
              'logs:CreateLogStream',
              'logs:PutLogEvents',
              'logs:DescribeLogStreams',
              'logs:FilterLogEvents',
              'logs:DeleteRequestLogGroup',
              'logs:UpdateRequestLogGroup',
              'logs:DescribeLogStreams',
              'logs:DescribeLogGroups',
            ],
            Resource: '*',
          },
          {
            Effect: 'Allow',
            Action: 'lambda:InvokeFunction',
            Resource: '*',
          },
          {
            Effect: 'Allow',
            Action: 'sqs:SendMessage',
            Resource: '*',
          },
        ],
      },
    },
    vpc: {
      securityGroupIds: [{ Ref: 'SecurityGroup' }],
      subnetIds: '${self:custom.subnetIds.${sls:stage}}' as unknown as [],
    },
    environment: {
      AWS_NODEJS_CONNECTION_REUSE_ENABLED: '1',
      NODE_OPTIONS: '--enable-source-maps --stack-trace-limit=1000',
      APP_NAME: '${self:service}',
      NODE_ENV: '${env:NODE_ENV}',
      DB_SECRETS_MANAGER: '${env:DB_SECRETS_MANAGER}',
      PIN_ENCRYPTER_SECRETS_MANAGER: '${env:PIN_ENCRYPTER_SECRETS_MANAGER}',
      AWS_APP_CONFIG_APPLICATION: '${env:AWS_APP_CONFIG_APPLICATION}',
      AWS_APP_CONFIG_ENVIRONMENT: '${env:AWS_APP_CONFIG_ENVIRONMENT}',
      AWS_APP_CONFIG_CONFIGURATION: '${env:AWS_APP_CONFIG_CONFIGURATION}',
      SECURE_CONTACT_MINIMAL_DAYS: '2',
      DEADLINE_IN_HOURS_FOR_ANALYSIS: '43',
      ACCESS_TOKEN_RDS_SECRETS_MANAGER:
        '${env:ACCESS_TOKEN_RDS_SECRETS_MANAGER}',
      DB_PROXY_SECRETS_MANAGER: '${env:DB_PROXY_SECRETS_MANAGER}',
      ENABLE_RDS_PROXY: '${env:ENABLE_RDS_PROXY}',
      CURRENT_ENVIRONMENT: '${env.CURRENT_ENVIRONMENT}',
    },
  },
  layers: {
    layerPixMyLimitsNodeModules: {
      path: 'lambda-layer-nd',
      name: 'LayerPixMyLimitsNodeModules${capitalize(${opt:stage})}',
      description: 'Layer com as bibliotecas do projeto pocconsumerlayers',
      compatibleRuntimes: ['nodejs18.x'],
      compatibleArchitectures: ['x86_64', 'arm64'],
    },
  },
  functions: {
    createLimitChageRequest,
    updateTransactionLimit,
    getTransactionLimitIndirect,
    getTransactionLimitIndirectByOwnership,
    createNightTimeRequest,
    updateNightTimeRequest,
    createSecureContact,
    getAllSecureContact,
    getSecureContact,
    deleteSecureContact,
    createTransactionLimitIndirect,
    createDefaultLimitsForAccountByBackoffice,
  },

  resources: {
    Resources: {
      SecurityGroup: {
        Type: 'AWS::EC2::SecurityGroup',
        Properties: {
          GroupDescription: 'SG for pix payments',
          VpcId: '${self:custom.vpcId.${sls:stage}}',
          SecurityGroupEgress: [
            {
              IpProtocol: 'tcp',
              FromPort: 0,
              ToPort: 65535,
              CidrIp: '0.0.0.0/0',
            },
          ],
        },
      },
    },
  },
  package: {
    individually: true,
    exclude: ['local-authorizers.js'],
    include: ['src/certificates/*'],
  },
  custom: {
    esbuild: {
      bundle: true,
      minify: false,
      plugins: './pluginsEsBuild.js',
      sourcemap: true,
      exclude: ['aws-sdk'],
      target: 'node18',
      define: { 'require.resolve': undefined },
      platform: 'node',
      concurrency: 10,
    },
    vpcId: {
      dev: 'vpc-0f2761d58223dfec3',
      hml: 'vpc-068a8553b414305e1',
      prd: 'vpc-0f58ea61e75d7d801',
    },
    proxyARN: {
      dev: 'arn:aws:rds-db:us-east-1:714307783515:dbuser:prx-0ca3d70d5c86d1820',
      hml: 'arn:aws:rds-db:us-east-1:355430234621:dbuser:prx-03ef13dfc83658006',
      prd: 'arn:aws:rds-db:us-east-1:449647456576:dbuser:prx-05ac45fd53222f345',
    },
    subnetIds: {
      dev: [
        'subnet-0b2e0affef89dc558',
        'subnet-0121b0769993a26bf',
        'subnet-0a29dfa6fc692fdb7',
      ],
      hml: [
        'subnet-01914f3865c32e49c',
        'subnet-01fddc08b5199106b',
        'subnet-0c59095658ac1f62c',
      ],
      prd: [
        'subnet-0ede8c66b3b4853dd',
        'subnet-0ce97f48dd6e245a0',
        'subnet-030105350f2ad5215',
      ],
    },
    domain: {
      dev: 'dev.apps.pagol.com.br',
    },
    customDomain: {
      enabled: true,
      apiType: 'rest',
      domainName: 'pix-my-limits.${self:custom.domain.${self:provider.stage}}',
      stage: '${self:provider.stage}',
      basePath: 'v1',
      certificateName: '${self:custom.domain.${self:provider.stage}}',
      endpointType: 'edge',
      autoDomain: true,
    },
    scripts: {
      hooks: {
        'after:package:createDeploymentArtifacts': 'npm run normalizeZips',
      },
    },
  },
};

if (ENVIRONMENT !== 'dev') {
  // Remover criação de Domínio
  if (Array.isArray(serverlessConfiguration.plugins)) {
    const index = serverlessConfiguration.plugins.indexOf(
      'serverless-domain-manager'
    );
    if (index > -1) {
      console.log('Removendo a criação de domínio');
      serverlessConfiguration.plugins.splice(index, 1);
    }
  }
  delete serverlessConfiguration.custom.customDomain;
  const securityGroup =
    serverlessConfiguration?.resources?.Resources?.SecurityGroup;
  delete serverlessConfiguration?.resources?.Resources;
  serverlessConfiguration.resources = {
    Resources: {
      SecurityGroup: securityGroup,
    },
  };
}

module.exports = serverlessConfiguration;
