export interface UpdateTransactionLimitsChangeRequestInputPort {
  execute(limit: number): Promise<void>;
}
