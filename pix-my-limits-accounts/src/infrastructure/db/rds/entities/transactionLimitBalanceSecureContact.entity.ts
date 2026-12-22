import BaseEntity from './base.entity';
import { Column, Entity } from 'typeorm';
import { TransactionLimtsBalanceSecureContact } from 'src/domain/entities/TransactionLimtsBalanceSecureContact';

@Entity('transaction-limits-balance-secure-contact')
export default class TransactionLimitBalanceSecureContactEntity
  extends BaseEntity
  implements TransactionLimtsBalanceSecureContact
{
  @Column({ type: 'uuid' })
  public secureContactId: string;

  @Column({ type: 'int' })
  public periodType: number;

  @Column({ type: 'double' })
  public limitAnalysis: number;

  @Column({ type: 'double' })
  public limit: number;

  @Column({ type: 'bool' })
  public analysis: boolean;
}
