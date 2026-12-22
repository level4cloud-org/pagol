import { TransactionLimitsIndirect } from '@domain/entities/TransactionLimitsIndirect';
import { Column, Entity } from 'typeorm';
import BaseEntity from './base.entity';

@Entity('transaction-limits-indirect')
export default class TransactionLimitsIndirectEntity
  extends BaseEntity
  implements TransactionLimitsIndirect
{
  @Column({ type: 'varchar' })
  public accountId: string;

  @Column({ type: 'int' })
  public periodType: number;

  @Column({ type: 'float8' })
  public limit: number;

  @Column({ type: 'int' })
  public ownershipType: number;

  // @Column({ type: 'int' })
  // public nightLimitType: number;

  @Column({ type: 'int' })
  public personType?: number;

  @Column({ type: 'varchar' })
  public secureContactId?: string;
}
