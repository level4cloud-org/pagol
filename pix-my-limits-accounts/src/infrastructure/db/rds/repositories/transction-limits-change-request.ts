import { RequestStatus } from '@application/enums/RequestStatusEnum';
import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { In, LessThan, Repository } from 'typeorm';
import { connectionSingleton } from '../config';
import TransactionLimitsChangeRequestEntity from '../entities/transction-limits-change-request.entity';

export class TransactionLimitsChangeRequestRepository
  implements IRepositoryTransactionLimitsChangeRequestOutputPort
{
  private repository: Repository<TransactionLimitsChangeRequestEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(TransactionLimitsChangeRequestEntity);
  }

  async update(
    id: string,
    entity: TransactionLimitsChangeRequestEntity
  ): Promise<void> {
    await this.initialize();
    await this.repository.update(id, entity);
  }

  // async deleteById(id: string): Promise<void> {
  //   await this.initialize();
  //   this.logRepository.delete(id);
  // }

  // async findById(id: string): Promise<LogEntity> {
  //   await this.initialize();
  //   let query = this.logRepository.createQueryBuilder('operation-log');

  //   query = query.where('externalId =:id', { id: `${id}` });

  //   const operationLogs = await query.getOne();
  //   return operationLogs;
  // }

  // async findAll(): Promise<LogEntity[]> {
  //   await this.initialize();
  //   const query = this.logRepository.createQueryBuilder('operation-log');

  //   const operationLogs = await query.getMany();
  //   return operationLogs;
  // }

  async create(entity: TransactionLimitsChangeRequestEntity): Promise<void> {
    await this.initialize();
    try {
      await this.repository.save(entity);
    } catch (error) {
      console.log('TransactionLimitsChangeRequestRepository', error);
      throw new Error(error);
    }
  }

  async findByAccountId(
    id: string
  ): Promise<TransactionLimitsChangeRequestEntity[]> {
    await this.initialize();
    try {
      const res = await this.repository.find({
        where: {
          accountId: id,
          status: RequestStatus.OPEN,
        },
      });
      return res;
    } catch (error) {
      console.log('TransactionLimitsChangeRequestRepository', error);
      throw new Error(error);
    }
  }

  async findByStatusOpen(
    limit: number,
    status: RequestStatus
  ): Promise<TransactionLimitsChangeRequestEntity[]> {
    await this.initialize();
    try {
      const lastDay = new Date();
      const DEADLINE_IN_HOURS_FOR_ANALYSIS =
        Number(process.env.DEADLINE_IN_HOURS_FOR_ANALYSIS) || 24;
      lastDay.setHours(lastDay.getHours() - DEADLINE_IN_HOURS_FOR_ANALYSIS);
      const res = await this.repository.find({
        where: {
          status: status,
          createdAt: LessThan(lastDay),
        },
        take: limit,
      });
      return res;
    } catch (error) {
      console.log('TransactionLimitsChangeRequestRepository', error);
      throw new Error(error);
    }
  }

  async findByAccountIdAndTypes(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<TransactionLimitsChangeRequestEntity> {
    try {
      await this.initialize();
      const pT = personType ? personType : null;
      return await this.repository.findOne({
        where: {
          accountId: id,
          periodType: periodType,
          ownershipType: ownershipType,
          personType: pT,
        },
      });
    } catch (error) {
      console.log('TransactionLimitsChangeRequestRepository', error);
      throw new Error(error);
    }
  }

  async findByAccountIdAndTypesAndStatus(
    id: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    status: RequestStatus[],
    personType?: PersonType,
    secureContactId?: string
  ): Promise<TransactionLimitsChangeRequestEntity[]> {
    try {
      await this.initialize();
      const pT = personType ? personType : null;
      const secureContact = secureContactId ? secureContactId : null;
      const res = await this.repository.find({
        where: {
          accountId: id,
          periodType: periodType,
          ownershipType: ownershipType,
          personType: pT,
          status: In(status),
          secureContactId: secureContact,
        },
      });
      return res;
    } catch (error) {
      console.log('TransactionLimitsChangeRequestRepository', error);
      throw new Error(error);
    }
  }
}
