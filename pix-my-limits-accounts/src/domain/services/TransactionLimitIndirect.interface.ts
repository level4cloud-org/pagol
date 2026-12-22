import TransactionLimitsChangeRequestEntity from '@infra/db/rds/entities/transction-limits-change-request.entity';

export interface TransactionLimitsIndirect {
  execute(transctions: TransactionLimitsChangeRequestEntity): Promise<void>;
}
