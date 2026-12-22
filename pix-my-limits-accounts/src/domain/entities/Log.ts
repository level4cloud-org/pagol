export interface Log {
  userId?: string;
  paymentAccountId: string;
  transactionId: string;
  accountId: string;
  traceId?: string;
  action: string;
  level: string;
  message: string;
  externalId: string;
  metadataId: string;
  taxIdentifier: string;
}
