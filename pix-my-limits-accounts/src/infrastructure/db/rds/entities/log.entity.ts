import { Log } from 'src/domain/entities/Log';
import BaseEntity from './base.entity';
import { Column, Entity } from 'typeorm';

@Entity('operation-log')
export default class LogEntity extends BaseEntity implements Log {
  @Column({ type: 'varchar' })
  public userId?: string;

  @Column({ type: 'varchar' })
  public paymentAccountId: string;

  @Column({ type: 'varchar' })
  public transactionId: string;

  @Column({ type: 'varchar' })
  public accountId: string;

  @Column({ type: 'varchar' })
  public traceId?: string;

  @Column({ type: 'varchar' })
  action: string;

  @Column({ type: 'varchar' })
  level: string;

  @Column({ type: 'varchar' })
  message: string;

  @Column({ type: 'varchar' })
  externalId: string;

  @Column({ type: 'varchar' })
  metadataId: string;

  @Column({ type: 'varchar' })
  taxIdentifier: string;
}
