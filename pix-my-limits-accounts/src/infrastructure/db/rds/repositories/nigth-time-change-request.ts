import { RequestStatus } from '@application/enums/RequestStatusEnum';
import { IRepositoryOutputPortNightTimeRequest } from '@application/ports/output/IRepositoryOutputPortNightTimeRequest';
import { LessThan, Repository } from 'typeorm';
import { connectionSingleton } from '../config';
import NightTimeChangeRequestEntity from '../entities/nigth-time-change-request.entity';
export class NightTimeRequestRepository
  implements IRepositoryOutputPortNightTimeRequest
{
  private repository: Repository<NightTimeChangeRequestEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(NightTimeChangeRequestEntity);
  }

  async update(
    id: string,
    entity: NightTimeChangeRequestEntity
  ): Promise<void> {
    await this.initialize();
    this.repository.update(id, entity);
  }

  async deleteById(id: string): Promise<void> {
    await this.initialize();
    this.repository.delete(id);
  }

  async findById(id: string): Promise<NightTimeChangeRequestEntity> {
    await this.initialize();
    let query = this.repository.createQueryBuilder('night-time-change-request');
    query = query.where('id=:id', { id: `${id}` });
    const nightTimeChangeRequest = await query.getOne();
    return nightTimeChangeRequest;
  }

  async findAll(): Promise<NightTimeChangeRequestEntity[]> {
    await this.initialize();
    const query = this.repository.createQueryBuilder(
      'night-time-change-request'
    );
    const entity = await query.getMany();
    return entity;
  }

  async create(entity: NightTimeChangeRequestEntity): Promise<void> {
    await this.initialize();
    const today = new Date();
    entity.createdAt = today;
    entity.updatedAt = today;
    console.log(this.repository);
    try {
      await this.repository.save(entity);
    } catch (error) {
      console.log('Repository', error);
      throw new Error(error);
    }
  }

  async findByAccountId(id: string): Promise<NightTimeChangeRequestEntity[]> {
    await this.initialize();
    return this.repository.findBy({
      accountId: id,
      status: RequestStatus.OPEN,
    });
  }

  async findNightTimeChangeOpen(
    limit: number
  ): Promise<NightTimeChangeRequestEntity[]> {
    await this.initialize();
    const lastDay = new Date();
    const DEADLINE_IN_HOURS_FOR_ANALYSIS =
      Number(process.env.DEADLINE_IN_HOURS_FOR_ANALYSIS) || 24;
    lastDay.setHours(lastDay.getHours() - DEADLINE_IN_HOURS_FOR_ANALYSIS);
    const res = await this.repository.find({
      where: {
        status: RequestStatus.OPEN,
        createdAt: LessThan(lastDay),
      },
      take: limit,
    });
    return res;
  }
}
