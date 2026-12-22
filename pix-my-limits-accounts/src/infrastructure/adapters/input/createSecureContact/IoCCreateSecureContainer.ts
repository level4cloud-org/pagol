import { CreateSecureContactInputPort } from 'src/application/ports/input/CreatSecureContactInputPort';
import { CreateSecureContactManagerUseCase } from 'src/application/usecases/CreateSecureContactManagerUseCase';
import { SecureContactRepository } from 'src/infrastructure/db/rds/repositories/SecureContact';
import { TransactionLimitsIndirectRepository } from 'src/infrastructure/db/rds/repositories/transction-limits-indirect';
import { IRepositorySettingsOutputPort } from '../../../../application/ports/output/IRepositorySettingsOutputPort';
import { SettingsRepository } from '../../../db/rds/repositories/settings';

export class IoCCreateSecureContactContainer {
  private secureContactRepository;

  private transactionLimitsIndirectRepository;

  private repositorySetting: IRepositorySettingsOutputPort;

  private createSecureContactlManagerUseCase: CreateSecureContactInputPort;

  constructor() {
    this.secureContactRepository = new SecureContactRepository();
    this.transactionLimitsIndirectRepository =
      new TransactionLimitsIndirectRepository();
    this.repositorySetting = new SettingsRepository();

    this.createSecureContactlManagerUseCase =
      new CreateSecureContactManagerUseCase(
        this.secureContactRepository,
        this.transactionLimitsIndirectRepository,
        this.repositorySetting
      );
  }

  createSecureContactManagerUseCase(): CreateSecureContactInputPort {
    return this.createSecureContactlManagerUseCase;
  }
}
