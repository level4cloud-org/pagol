import { Logger } from '@pagol/lib-logger-node';
import { LogOperatorActionEnum } from 'src/application/enums/LogOperatorEnum';

interface IDeviceInfo {
  availableStorage: number;
  carrier: string;
  deviceId: string;
  deviceType: number;
  platform: string;
  manufacturer: string;
  model: string;
  macAddress: string;
  deviceOSVersion: string;
  appVersion: string;
}

interface IPosition {
  coords: {
    latitude: string;
    longitude: string;
    altitude: string;
    accuracy: string;
    altitudeAccuracy: string;
    heading: string;
    speed: string;
  };
  timestamp: number;
}

interface IMetadata {
  operationId?: string;
  deviceInfo?: IDeviceInfo;
  position?: IPosition;
  requestId?: string;
  ipAddress?: string;
  type?: string;
  hash?: string;
  id?: string;
}

export interface RequestRegisterBussinessLog {
  externalId?: string;
  level: 'info' | 'error' | 'Log';
  traceId?: string;
  accountId?: string;
  paymentAccountId?: string;
  transactionId?: string;
  userId?: string;
  action: LogOperatorActionEnum;
  actionId?: string;
  metadata?: IMetadata;
  message?: string;
  err?: Error;
  custom?: { [key: string]: string | number | boolean };
  metadataId?: string;
  taxIdentifier?: string;
}

export type RequestRegisterAppLog = {
  action: LogOperatorActionEnum;
  message: string;
  logData?: unknown;
  accountId?: string;
};

const loggerService = new Logger();
loggerService.initialize({
  debug: true,
  enviroment: process.env.CURRENT_ENVIROMENT,
});

export async function registerBusinessLog(
  data: RequestRegisterBussinessLog
): Promise<void> {
  await loggerService.createBusinessLogger(data);
}

export function registerApplicationLogInfo(data: RequestRegisterAppLog): void {
  loggerService.createLog({ ...data, level: 'info' });
}

export function registerApplicationLogError(data: RequestRegisterAppLog): void {
  loggerService.errorLog({ ...data, level: 'error' });
}

export async function registerApplicationLogByGroup(
  groupName: string,
  streamName: string,
  data: RequestRegisterAppLog
): Promise<void> {
  await loggerService.createlogByGroup(
    groupName,
    streamName,
    JSON.stringify(data)
  );
}

export const instanceLogger = loggerService;
