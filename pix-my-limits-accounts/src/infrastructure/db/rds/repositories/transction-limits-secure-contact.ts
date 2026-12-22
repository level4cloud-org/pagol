import { IRepositoryTransactionLimitsSecureContactOutputPort } from 'src/application/ports/output/IRepositoryTransactionLimitsSecureContactOutputPort';
import { Repository } from 'typeorm';
import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '../../../../application/enums/TransactionLimitsEnum';
import { connectionSingleton } from '../config';
import TransactionLimitsSecureContactEntity from '../entities/transaction-limits-secure-contact.entity';

export class TransactionLimitsSecureContactRepository
  implements IRepositoryTransactionLimitsSecureContactOutputPort
{
  private repository: Repository<TransactionLimitsSecureContactEntity>;

  private async initialize() {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(TransactionLimitsSecureContactEntity);
  }

  async findBySecureContactId(
    id: string
  ): Promise<TransactionLimitsSecureContactEntity[]> {
    await this.initialize();
    try {
      return await this.repository.find({
        where: {
          secureContactId: id,
        },
        order: {
          ownershipType: 'ASC',
          periodType: 'ASC',
        },
      });
    } catch (error) {
      console.log('Repository', error);
      throw new Error(error);
    }
  }

  async findBySecureContactIdAndTypes(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<TransactionLimitsSecureContactEntity> {
    await this.initialize();
    try {
      const person = personType ? personType : null;
      return await this.repository.findOneBy({
        secureContactId: id,
        periodType: periodType,
        ownershipType: ownershipType,
        personType: person,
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
    entity: Partial<TransactionLimitsSecureContactEntity>
  ): Promise<void> {
    try {
      console.log(
        'parameters',
        accountId,
        periodType,
        ownershipType,
        personType
      );
      console.log('entity', entity);
      console.log('this.repository', JSON.stringify(this.repository));
      // const data = await this.repository.update({ accountId, periodType, ownershipType, personType }, { limit: entity.limit })
      const data = await this.findBySecureContactIdAndTypes(
        accountId,
        periodType,
        ownershipType,
        personType
      );
      data.limit = entity.limit;
      await this.repository.save(data);
    } catch (error) {
      console.log(error);
    }
  }
}
