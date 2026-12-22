import { Settings } from 'src/domain/entities/Settings';

export interface GetByKeySettingInputPort {
  execute(key: string): Promise<Settings[]>;
}
