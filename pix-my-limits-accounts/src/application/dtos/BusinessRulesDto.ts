export type RequestBusinessRuleDataDto = {
  requestId: string;
  accountId: string;
  paymentAccountId: string;
  userId: string;
  deviceId: string;
  authenticate?: Record<string, unknown>;
  transaction?: Record<string, unknown>;
  custom?: Record<string, unknown>;
};
