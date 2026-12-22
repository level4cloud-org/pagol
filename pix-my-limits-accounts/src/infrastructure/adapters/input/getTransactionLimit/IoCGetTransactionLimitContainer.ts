import { TransactionLimitsIndirectRepository } from 'src/infrastructure/db/rds/repositories/transction-limits-indirect';
import { GetTransactionLimitInputPort } from '../../../../application/ports/input/GetTransactionLimitInputPort';
import { IRepositorySettingsOutputPort } from '../../../../application/ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '../../../../application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { GetTransactionLimitUseCase } from '../../../../application/usecases/GetTransactionLimitUseCase';
import { SettingsRepository } from '../../../db/rds/repositories/settings';

export class IoCGetTransactionLimitContainer {
  private repository: IRepositoryTransactionLimitsIndirectOutputPort;

  private repositorySettings: IRepositorySettingsOutputPort;

  // private repositoryNightTimeTransactionLimits: IRepositoryNightTimeTransactionLimitsOutputPort;

  private getTransactionLimit: GetTransactionLimitInputPort;

  constructor() {
    this.repository = new TransactionLimitsIndirectRepository();
    this.repositorySettings = new SettingsRepository();
    // this.repositoryNightTimeTransactionLimits = new NightTimeTransactionLimitsRepository();

    this.getTransactionLimit = new GetTransactionLimitUseCase(
      this.repository,
      this.repositorySettings
      // this.repositoryNightTimeTransactionLimits
    );
  }

  getTransactionLimitUseCase(): GetTransactionLimitInputPort {
    return this.getTransactionLimit;
  }
}
