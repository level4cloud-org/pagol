import { IRepositorySettingsOutputPort } from '../ports/output/IRepositorySettingsOutputPort';
import { Settings } from 'src/domain/entities/Settings';
import { GetByKeySettingInputPort } from '../ports/input/GetByKeySettingInputPort';

export class GetByKeySettingsManagerUseCase
  implements GetByKeySettingInputPort
{
  constructor(private settingsRepository: IRepositorySettingsOutputPort) {}

  async execute(key: string): Promise<Settings[]> {
    try {
      return await this.settingsRepository.findByKey(key);
    } catch (err) {
      console.log(err);
      throw new Error();
    }
  }
}
