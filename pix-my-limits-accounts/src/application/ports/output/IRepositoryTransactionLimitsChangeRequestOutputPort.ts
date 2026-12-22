import { RequestStatus } from '@application/enums/RequestStatusEnum';
import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import TransactionLimitsChangeRequestEntity from '@infra/db/rds/entities/transction-limits-change-request.entity';

export interface IRepositoryTransactionLimitsChangeRequestOutputPort {
  create(entity: TransactionLimitsChangeRequestEntity): Promise<void>;
  update(
    id: string,
    entity: TransactionLimitsChangeRequestEntity
  ): Promise<void>;
  // deleteById(id: string): Promise<void>;
  // findById(id: string): Promise<TransactionLimitsChangeRequestEntity | null>;
  // findAll(): Promise<TransactionLimitsChangeRequestEntity[]>;
  findByAccountId(id: string): Promise<TransactionLimitsChangeRequestEntity[]>;
  findByStatusOpen(
    limit: number,
    status: RequestStatus
  ): Promise<TransactionLimitsChangeRequestEntity[]>;

  findByAccountIdAndTypes(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType,
    secureContactId?: string
  ): Promise<TransactionLimitsChangeRequestEntity>;
  findByAccountIdAndTypesAndStatus(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    status: RequestStatus[],
    personType?: PersonType,
    secureContactId?: string
  ): Promise<TransactionLimitsChangeRequestEntity[]>;
}
