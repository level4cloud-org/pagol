import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import TransactionLimitsIndirectEntity from '@infra/db/rds/entities/transction-limits-indirect.entity';
export interface IRepositoryTransactionLimitsIndirectOutputPort {
  updateById(
    id: string,
    entity: TransactionLimitsIndirectEntity
  ): Promise<void>;
  findByAccountId(
    id: string
  ): Promise<TransactionLimitsIndirectEntity[] | null>;
  findByAccountIdByOwnership(
    accountId: string,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<TransactionLimitsIndirectEntity[]>;
  findByAccountIdAndTypes(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType,
    secureContactId?: string
  ): Promise<TransactionLimitsIndirectEntity | null>;
  updateByParameters(
    accountId: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType: PersonType,
    secureContactId: string,
    entity: Partial<TransactionLimitsIndirectEntity>
  ): Promise<void>;
  create(entity: TransactionLimitsIndirectEntity): Promise<void>;
  onboardingPixIndirect(
    accountId: string,
    limits: Record<string, string>
  ): Promise<void>;
}
