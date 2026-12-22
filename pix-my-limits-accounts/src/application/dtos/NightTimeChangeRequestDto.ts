import { PeriodType } from '@application/enums/TransactionLimitsEnum';

export type NightTimeChangeRequestDto = {
  accountId: string;
  paymentAccountId: string;
  authenticate: {
    pin: string;
    attempts: number;
  };
  deviceId?: string;
  requestId?: string;
  userId?: string;
  period: PeriodType;
};
