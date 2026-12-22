import NightTimeTransactionLimitsEntity from '@infra/db/rds/entities/night-time-transaction-limits.entity';
export interface IRepositoryNightTimeTransactionLimitsOutputPort {
  updateByAccountId(
    id: string,
    entity: Partial<NightTimeTransactionLimitsEntity>
  ): Promise<void>;

  getnightTime(accountId: string): Promise<NightTimeTransactionLimitsEntity>;
  create(entity: NightTimeTransactionLimitsEntity): Promise<void>;
}
