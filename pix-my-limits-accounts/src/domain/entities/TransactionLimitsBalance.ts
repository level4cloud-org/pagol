import {
  OwnershipType,
  PersonType,
} from '../../application/enums/TransactionLimitsEnum';

export interface TransactionLimitsBalance {
  transactionIndirectId: string;
  value: number;
}

export interface TransactionLimitsBalanceDto {
  accountId: string;
  value: number;
  personType?: PersonType;
  ownershipType: OwnershipType;
}
