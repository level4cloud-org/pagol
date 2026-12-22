import {
  OwnershipType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';

export interface GetTransactionLimitByOwnershipInputPort {
  execute(
    accountId: string,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<unknown>;
}
