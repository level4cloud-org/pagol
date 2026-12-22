import { TransactionLimitsChangeRequestDto } from '@application/dtos/TransactionLimitsChangeRequestDto';

export interface CreateTransactionLimitsChangeRequestInputPort {
  execute(bodyLog: TransactionLimitsChangeRequestDto): Promise<void>;
}
