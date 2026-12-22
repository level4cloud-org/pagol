import { NightlyTimeType } from '@application/enums/TransactionLimitsEnum';
import { NightTimeTransactionLimit } from '@domain/entities/NightTimeTransactionLimit';
import { Column, Entity } from 'typeorm';
import BaseEntity from './base.entity';
@Entity('night-time-transaction-limits')
export default class NightTimeTransactionLimitsEntity
  extends BaseEntity
  implements NightTimeTransactionLimit
{
  @Column({ type: 'varchar' })
  accountId: string;

  @Column({ type: 'int' })
  period: NightlyTimeType;
}
