import { RequestStatus } from '@application/enums/RequestStatusEnum';
import { NightTimeChangeRequest } from '@domain/entities/NightTimeChangeRequest';
import { Column, Entity } from 'typeorm';
import BaseEntity from './base.entity';
@Entity('night-time-change-request')
export default class NightTimeChangeRequestEntity
  extends BaseEntity
  implements NightTimeChangeRequest
{
  @Column({ type: 'varchar' })
  accountId: string;

  @Column({ type: 'int' })
  period: number;

  @Column({ type: 'int' })
  status: RequestStatus;
}
