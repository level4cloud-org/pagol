import { TransactionLimitBalanceVerify } from '@application/ports/output/IRepositoryTransactionLimitsBalanceOutputPort';
import { TransactionLimitsBalanceDto } from '@domain/entities/TransactionLimitsBalance';

export interface GetTransactionLimitsBalanceInputPort {
  execute(
    bodyLog: TransactionLimitsBalanceDto
  ): Promise<TransactionLimitBalanceVerify>;
}
