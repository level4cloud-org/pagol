import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';

export type TransactionLimitsChangeRequestDto = {
  accountId: string;
  paymentAccountId: string;
  authenticate: {
    pin: string;
    attempts: number;
  };
  deviceId: string;
  requestId: string;
  userId: string;
  periodType: PeriodType;
  limit: number;
  ownershipType: OwnershipType;
  personType?: PersonType;
  secureContactId?: string;
};
