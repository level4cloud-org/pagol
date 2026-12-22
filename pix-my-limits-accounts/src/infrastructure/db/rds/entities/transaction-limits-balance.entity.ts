import { TransactionLimitsBalance } from '@domain/entities/TransactionLimitsBalance';
import { Column, Entity } from 'typeorm';
import BaseEntity from './base.entity';

@Entity('transaction_limits_balance')
export default class TransactionLimitsBalanceEntity
  extends BaseEntity
  implements TransactionLimitsBalance
{
  @Column({ type: 'varchar' })
  public transactionIndirectId: string;

  @Column({ type: 'float8' })
  public value: number;
}
