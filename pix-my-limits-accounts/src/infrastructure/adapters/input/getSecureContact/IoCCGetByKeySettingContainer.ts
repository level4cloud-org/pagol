import { GetByKeySettingInputPort } from 'src/application/ports/input/GetByKeySettingInputPort';
import { IRepositorySettingsOutputPort } from 'src/application/ports/output/IRepositorySettingsOutputPort';
import { GetByKeySettingsManagerUseCase } from 'src/application/usecases/GetByKeySettingsManagerUseCase';
import { SettingsRepository } from '@infra/db/rds/repositories/settings';

export class IoCCGetByKeySettingContainer {
  private settingsRepository: IRepositorySettingsOutputPort;

  private getByKeyManagerUseCase: GetByKeySettingInputPort;

  constructor() {
    this.settingsRepository = new SettingsRepository();

    this.getByKeyManagerUseCase = new GetByKeySettingsManagerUseCase(
      this.settingsRepository
    );
  }

  getByKeySettingUseCase(): GetByKeySettingInputPort {
    return this.getByKeyManagerUseCase;
  }
}
