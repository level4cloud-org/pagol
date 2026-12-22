import { TransactionLimitsBalanceDto } from '@domain/entities/TransactionLimitsBalance';

export interface CreateTransactionLimitsBalanceInputPort {
  execute(bodyLog: TransactionLimitsBalanceDto): Promise<void>;
}
