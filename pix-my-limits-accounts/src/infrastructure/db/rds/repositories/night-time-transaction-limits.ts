import { IRepositoryNightTimeTransactionLimitsOutputPort } from '@application/ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { Repository } from 'typeorm';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../config';
import NightTimeTransactionLimitsEntity from '../entities/night-time-transaction-limits.entity';
export class NightTimeTransactionLimitsRepository
  implements IRepositoryNightTimeTransactionLimitsOutputPort
{
  private repository: Repository<NightTimeTransactionLimitsEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(NightTimeTransactionLimitsEntity);
  }

  async updateByAccountId(
    id: string,
    entity: Partial<NightTimeTransactionLimitsEntity>
  ): Promise<void> {
    await this.initialize();
    await this.repository.update({ accountId: id }, entity);
  }

  async getnightTime(
    accountId: string
  ): Promise<NightTimeTransactionLimitsEntity> {
    await this.initialize();
    return this.repository.findOneBy({ accountId });
  }

  async create(entity: NightTimeTransactionLimitsEntity): Promise<void> {
    await this.initialize();

    try {
      await this.repository.save(entity);
    } catch (err) {
      registerApplicationLogError(err);
      throw err;
    }
  }
}
