import { TransactionLimitsChangeRequest } from '@domain/entities/TransactionLimitsChangeRequest';
import { Column, Entity } from 'typeorm';
import BaseEntity from './base.entity';

@Entity('transation-limits-change-request')
export default class TransactionLimitsChangeRequestEntity
  extends BaseEntity
  implements TransactionLimitsChangeRequest
{
  @Column({ type: 'varchar' })
  public accountId: string;

  @Column({ type: 'int' })
  public periodType: number;

  @Column({ type: 'float8' })
  public limit: number;

  @Column({ type: 'int' })
  public ownershipType: number;

  @Column({ type: 'int' })
  public status: number;

  @Column({ type: 'int' })
  public personType?: number;

  @Column({ type: 'varchar' })
  public secureContactId?: string;

  @Column({ type: 'float8' })
  oldLimit: number;
}
