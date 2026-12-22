import { Settings } from '../../../domain/entities/Settings';
export interface IRepositorySettingsOutputPort {
  find(keys: string[]): Promise<Settings[]>;
  findByKey(keys: string): Promise<Settings[]>;
}
