import { GetTransactionLimitByOwnershipInputPort } from '@application/ports/input/GetTransactionLimitByOwnershipInputPort';
import { IRepositorySettingsOutputPort } from '@application/ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { GetTransactionLimitByOwnershipUseCase } from '@application/usecases/GetTransactionLimitByOwnershipUseCase';
import { SettingsRepository } from '@infra/db/rds/repositories/settings';
import { TransactionLimitsIndirectRepository } from '@infra/db/rds/repositories/transction-limits-indirect';

export class IoCGetTransactionLimitByOwnershipContainer {
  private repository: IRepositoryTransactionLimitsIndirectOutputPort;

  private repositorySettings: IRepositorySettingsOutputPort;

  private getTransactionLimitByOwnership: GetTransactionLimitByOwnershipInputPort;

  constructor() {
    this.repository = new TransactionLimitsIndirectRepository();
    this.repositorySettings = new SettingsRepository();

    this.getTransactionLimitByOwnership =
      new GetTransactionLimitByOwnershipUseCase(
        this.repository,
        this.repositorySettings
      );
  }

  getTransactionLimitByOwnershipUseCase(): GetTransactionLimitByOwnershipInputPort {
    return this.getTransactionLimitByOwnership;
  }
}
