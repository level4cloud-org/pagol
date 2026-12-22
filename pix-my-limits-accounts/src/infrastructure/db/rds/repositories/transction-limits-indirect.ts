import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { Repository } from 'typeorm';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../config';
import TransactionLimitsIndirectEntity from '../entities/transction-limits-indirect.entity';

export class TransactionLimitsIndirectRepository
  implements IRepositoryTransactionLimitsIndirectOutputPort
{
  private repository: Repository<TransactionLimitsIndirectEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(TransactionLimitsIndirectEntity);
  }

  async updateById(
    id: string,
    entity: TransactionLimitsIndirectEntity
  ): Promise<void> {
    await this.initialize();
    await this.repository.update(id, entity);
  }

  async create(operationLog: TransactionLimitsIndirectEntity): Promise<void> {
    await this.initialize();

    try {
      await this.repository.save(operationLog);
    } catch (error) {
      console.log('Repository', error);
      throw error;
    }
  }

  async onboardingPixIndirect(
    accountId: string,
    limits: Record<string, string>
  ): Promise<void> {
    try {
      await this.initialize();
      const entities: TransactionLimitsIndirectEntity[] = [
        {
          accountId,
          periodType: PeriodType.DAILY,
          ownershipType: OwnershipType.SAME_OWNERSHIP,
          limit: parseFloat(limits.DAILY_SAME_OWNERSHIP_VALUE),
        },
        {
          accountId,
          periodType: PeriodType.NIGHTLY,
          ownershipType: OwnershipType.SAME_OWNERSHIP,
          limit: parseFloat(limits.NIGHTLY_SAME_OWNERSHIP_VALUE),
        },
        {
          accountId,
          periodType: PeriodType.DAILY,
          ownershipType: OwnershipType.OTHER_OWNERSHIP,
          limit: parseFloat(limits.DAILY_OTHER_OWNERSHIP_PERSON_VALUE),
          personType: PersonType.PERSON,
        },
        {
          accountId,
          periodType: PeriodType.NIGHTLY,
          ownershipType: OwnershipType.OTHER_OWNERSHIP,
          limit: parseFloat(limits.NIGHTLY_OTHER_OWNERSHIP_PERSON_VALUE),
          personType: PersonType.PERSON,
        },
        {
          accountId,
          periodType: PeriodType.DAILY,
          ownershipType: OwnershipType.OTHER_OWNERSHIP,
          limit: parseFloat(limits.DAILY_OTHER_OWNERSHIP_LEGAL_VALUE),
          personType: PersonType.LEGAL,
        },
        {
          accountId,
          periodType: PeriodType.NIGHTLY,
          ownershipType: OwnershipType.OTHER_OWNERSHIP,
          limit: parseFloat(limits.NIGHTLY_OTHER_OWNERSHIP_LEGAL_VALUE),
          personType: PersonType.LEGAL,
        },
        {
          accountId,
          periodType: PeriodType.DAILY,
          ownershipType: OwnershipType.WITHDRAW_CHANGE,
          limit: parseFloat(limits.DAILY_WITHDRAW_CHANGE_VALUE),
        },
        {
          accountId,
          periodType: PeriodType.NIGHTLY,
          ownershipType: OwnershipType.WITHDRAW_CHANGE,
          limit: parseFloat(limits.NIGHTLY_WITHDRAW_CHANGE_VALUE),
        },
      ];

      await this.repository.save(entities);
    } catch (err) {
      registerApplicationLogError(err);
      throw err;
    }
  }

  async findByAccountId(
    id: string
  ): Promise<TransactionLimitsIndirectEntity[]> {
    await this.initialize();
    try {
      const queryBuilder = this.repository
        .createQueryBuilder('tli')
        .select('tli.*')
        .addSelect('nttl."period"')
        .addSelect((subQuery) => {
          return subQuery
            .select('COUNT(*)', 'isUnderAnalysis')
            .from('transation-limits-change-request', 'tlcr')
            .where('tlcr.accountId = tli.accountId')
            .andWhere('tlcr.periodType = tli.periodType')
            .andWhere(
              'coalesce(tlcr.personType,0) = coalesce(tli.personType,0)'
            )
            .andWhere('tlcr.ownershipType = tli.ownershipType')
            .andWhere('tlcr.status IN (0, 2)'); //TODO: ajusta para enum
        }, 'isUnderAnalysis')
        .addSelect((sub) => {
          return sub
            .select('COUNT(*)')
            .from('night-time-change-request', 'ntcr')
            .where('ntcr.accountId = tli.accountId')
            .andWhere('ntcr.status IN (0, 2)');
        }, 'NightTimeIsUnderAnalysis')
        .innerJoin(
          'night-time-transaction-limits',
          'nttl',
          'nttl.accountId = tli.accountId'
        )
        .where('tli.accountId = :accountId', { accountId: id })
        .andWhere('tli.ownershipType IN (1,2,3)');

      const results = await queryBuilder.getRawMany();
      return results;
    } catch (error) {
      console.log('Repository', error);
      throw new Error(error);
    }
  }

  async findByAccountIdByOwnership(
    accountId: string,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<TransactionLimitsIndirectEntity[]> {
    try {
      await this.initialize();
      const queryBuilder = this.repository
        .createQueryBuilder('tli')
        .select('tli.*')
        .addSelect((subQuery) => {
          return subQuery
            .select('COUNT(*)', 'isUnderAnalysis')
            .from('transation-limits-change-request', 'tlcr')
            .where('tlcr.accountId = tli.accountId')
            .andWhere('tlcr.periodType = tli.periodType')
            .andWhere(
              'coalesce(tlcr.personType,0) = coalesce(tli.personType,0)'
            )
            .andWhere('tlcr.ownershipType = tli.ownershipType')
            .andWhere('tlcr.status IN (0, 2)');
        }, 'isUnderAnalysis')
        .where(
          'tli.accountId = :accountId AND tli.ownershipType = :ownershipType',
          { accountId: accountId, ownershipType: ownershipType }
        )
        .andWhere('tli.ownershipType IN (1,2,3)');

      if (personType && ownershipType === OwnershipType.OTHER_OWNERSHIP) {
        queryBuilder.andWhere('tli.personType = :personType', { personType });
      }

      const results = await queryBuilder.getRawMany();
      return results;
    } catch (error) {
      console.log('Repository', error);
      throw new Error(error);
    }
  }

  async findByAccountIdAndTypes(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType,
    secureContactId?: string
  ): Promise<TransactionLimitsIndirectEntity> {
    await this.initialize();
    try {
      const person = personType ? personType : null;
      const contactSecure = secureContactId ? secureContactId : null;
      return await this.repository.findOneBy({
        accountId: id,
        periodType: periodType,
        ownershipType: ownershipType,
        personType: person,
        secureContactId: contactSecure,
      });
    } catch (error) {
      console.log('Repository', error);
      throw new Error(error);
    }
  }

  async updateByParameters(
    accountId: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType: PersonType,
    secureContactId: string,
    entity: Partial<TransactionLimitsIndirectEntity>
  ): Promise<void> {
    try {
      await this.initialize();
      const data = await this.findByAccountIdAndTypes(
        accountId,
        periodType,
        ownershipType,
        personType,
        secureContactId
      );
      data.limit = entity.limit;
      await this.repository.save(data);
    } catch (error) {
      console.log(error);
    }
  }
}
