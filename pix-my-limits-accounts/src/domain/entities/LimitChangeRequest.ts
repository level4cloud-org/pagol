export interface LimitChangeRequest {
  accountId: string;
  type: number;
  ownership: number;
  status: number;
  previousAmount: number;
  newAmount: number;
  nightPeriod: number;
}
