/* eslint-disable @typescript-eslint/no-explicit-any */
// jest.config.ts
import type { Config } from '@jest/types';
import { execSync } from 'child_process';

const name = 'Pix My Limits Accounts';

const checkZero = (data: any) => {
  if (data.length == 1) {
    data = '0' + data;
  }
  return data;
};

const dateNow = () => {
  const today = new Date();
  let day = today.getDate() + '';
  let month = today.getMonth() + 1 + '';
  let year = today.getFullYear() + '';
  let hour = today.getHours() + '';
  let minutes = today.getMinutes() + '';
  let seconds = today.getSeconds() + '';

  day = checkZero(day);
  month = checkZero(month);
  year = checkZero(year);
  hour = checkZero(hour);
  minutes = checkZero(minutes);
  seconds = checkZero(seconds);

  const now =
    day + '/' + month + '/' + year + ' ' + hour + ':' + minutes + ':' + seconds;
  return now;
};

const configureReport = (branch: string) => {
  const isCI = process.env.CI;
  let execution = 'Desenvolvedor';
  if (isCI !== undefined && isCI !== null) {
    execution = 'Pipeline Bitbucket';
  }
  const dtNow = dateNow();

  return {
    publicPath: `./test-reports/jest`,
    filename: `${branch}.html`,
    inlineSource: true,
    pageTitle: `${name} - Branch : ${branch}`,
    customInfos: [
      { title: 'Branch', value: branch },
      { title: 'Executado por : ', value: execution },
      { title: 'Executado em : ', value: dtNow },
    ],
  };
};

const getCoverageDirectory = () => {
  const branch = execSync('git rev-parse --abbrev-ref HEAD').toString().trim();
  let path = '';
  if (branch === 'main' || branch === 'hml' || branch === 'dev') {
    path = `<rootDir>/test-reports/jest-coverage/${branch}`;
  } else {
    path = `<rootDir>/test-reports/jest-coverage/ff`;
  }

  return path;
};

const getReporters = (): any[] => {
  let branch = execSync('git rev-parse --abbrev-ref HEAD').toString().trim();
  if (branch !== 'main' && branch !== 'hml' && branch !== 'dev') {
    branch = 'ff';
  }

  const reporters: any = [
    'default',
    [
      'jest-sonar',
      {
        outputDirectory: `test-reports/jest-coverage/${branch}`,
        outputName: 'sonar-report.xml',
        reportedFilePath: 'relative',
        relativeRootDir: '<rootDir>/../',
      },
    ],
  ];

  if (
    process.env.CI !== undefined &&
    process.env.CI !== null &&
    process.env.CI === 'true'
  ) {
    reporters.push(['jest-html-reporters', configureReport(branch)]);
    reporters.push('@pagol/pagolbuild/dist/jest-report');
  }
  return reporters;
};

const config: Config.InitialOptions = {
  preset: 'ts-jest',
  testEnvironment: 'node',
  roots: ['<rootDir>/src'],
  coverageDirectory: getCoverageDirectory(),
  collectCoverage: true,
  coveragePathIgnorePatterns: [
    '/node_modules/',
    'test-reports',
    'src/application/ports/*',
    'src/application/enums/*',
    'src/application/domain/entities/*',
    'src/infrastructure/adapters/input/*',
    'src/domain/interfaces/*',
    'src/domain/entities/*',
  ],
  coverageReporters: ['json', 'lcov', 'text', 'clover', 'json-summary'],
  collectCoverageFrom: ['**/*.ts'],
  coverageProvider: 'v8',
  reporters: getReporters(),

  moduleNameMapper: {
    '^@functions/(.*)$': '<rootDir>/src/functions/$1',
    '^@application/(.*)$': '<rootDir>/src/application/$1',
    '^@domain/(.*)$': '<rootDir>/src/domain/$1',
    '^@infra/(.*)$': '<rootDir>/src/infrastructure/$1',
    '^@libs/(.*)$': '<rootDir>/src/libs/$1',
  },
};

export default config;
