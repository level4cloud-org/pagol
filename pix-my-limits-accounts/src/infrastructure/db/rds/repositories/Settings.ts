import { IRepositorySettingsOutputPort } from '@application/ports/output/IRepositorySettingsOutputPort';
import { Settings } from '@domain/entities/Settings';
import { In, Repository } from 'typeorm';
import { connectionSingleton } from '../config';
import SettingsEntity from '../entities/settings.entity';
export class SettingsRepository implements IRepositorySettingsOutputPort {
  private repository: Repository<SettingsEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(SettingsEntity);
  }

  async find(keys: string[]): Promise<Settings[]> {
    await this.initialize();
    const settings = await this.repository.findBy({
      key: In(keys),
    });
    return settings;
  }

  async findByKey(key: string): Promise<SettingsEntity[]> {
    let result;
    await this.initialize();
    try {
      const query = this.repository.query(
        `SELECT * FROM public.settings WHERE key LIKE '${key}%'`
      );
      result = await query;
    } catch (error) {
      console.log(error);
    }
    return result;
  }
}
