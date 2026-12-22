import NightTimeChangeRequestEntity from '@infra/db/rds/entities/nigth-time-change-request.entity';
export interface IRepositoryOutputPortNightTimeRequest {
  create(entity: NightTimeChangeRequestEntity): Promise<void>;
  update(id: string, log: NightTimeChangeRequestEntity): Promise<void>;
  deleteById(id: string): Promise<void>;
  findById(id: string): Promise<NightTimeChangeRequestEntity | null>;
  findAll(): Promise<NightTimeChangeRequestEntity[]>;
  findByAccountId(id: string): Promise<NightTimeChangeRequestEntity[]>;
  findNightTimeChangeOpen(
    limit: number
  ): Promise<NightTimeChangeRequestEntity[]>;
}
