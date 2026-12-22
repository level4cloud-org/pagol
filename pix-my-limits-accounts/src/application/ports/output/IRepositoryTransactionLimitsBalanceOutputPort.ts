import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { TransactionLimitsBalance } from '@domain/entities/TransactionLimitsBalance';

export interface TransactionLimitBalanceVerify {
  id: string;
  ownershipType: OwnershipType;
  limit: number;
  accountId: string;
  personType: PersonType;
  periodType: PeriodType;
  available: number;
  currentValue: number;
  secureContactId: string;
}
export interface IRepositoryTransactionLimitsBalanceOutputPort {
  create(entity: TransactionLimitsBalance): Promise<void>;

  find(
    accountId: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<TransactionLimitBalanceVerify>;
}
