export interface TransactionLimitsChangeRequest {
  accountId: string;
  periodType: number;
  limit: number;
  ownershipType: number;
  status: number;
  personType?: number;
  secureContactId?: string;
  oldLimit?: number;
}
