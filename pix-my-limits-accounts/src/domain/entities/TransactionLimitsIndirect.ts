export interface TransactionLimitsIndirect {
  accountId: string;
  periodType: number;
  limit: number;
  ownershipType: number;
  // nightLimitType: number;
  personType?: number;
}
