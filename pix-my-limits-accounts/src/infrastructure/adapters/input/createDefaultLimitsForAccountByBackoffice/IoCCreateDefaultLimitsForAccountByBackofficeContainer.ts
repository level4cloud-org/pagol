import { IRepositoryAccountOutputPort } from '@application/ports/output/IRepositoryAccountOutputPort';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '../../../../application/ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { IRepositorySettingsOutputPort } from '../../../../application/ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '../../../../application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { CreateTransactionLimitsIndirectUseCase } from '../../../../application/usecases/CreateTransactionLimitsIndirectUseCase';
import { NightTimeTransactionLimitsRepository } from '../../../db/rds/repositories/night-time-transaction-limits';
import { SettingsRepository } from '../../../db/rds/repositories/Settings';
import { TransactionLimitsIndirectRepository } from '../../../db/rds/repositories/transction-limits-indirect';
import { IValidateUnlimitedAccount } from '@domain/services/account/ValidateUnlimitedAccount/IValidateUnlimitedAccount';
import { AccountRdsRepository } from '@infra/db/rds/repositories/account-repository';
import { ValidateUnlimitedAccountService } from '@domain/services/account/ValidateUnlimitedAccount/ValidateUnlimitedAccountService';
import { IFeatureToggleService } from '@application/services/FeatureToggle/IFeatureToggleService';
import { FeatureToggleService } from '@application/services/FeatureToggle/FeatureToggleService';
import { FeatureToggle } from '@infra/featureToggle/FeatureToggle';

export class IoCCreateDefaultLimitsForAccountByBackofficeContainer {
  private readonly featureToggle: IFeatureToggleService;

  private readonly nigthTimeRequestRepository: IRepositoryNightTimeTransactionLimitsOutputPort;

  private readonly transactionLimitsIndirectRepository: IRepositoryTransactionLimitsIndirectOutputPort;

  private readonly settingsRepository: IRepositorySettingsOutputPort;

  private readonly createTransactionLimitsIndirectUseCase: CreateTransactionLimitsIndirectUseCase;

  private readonly repositoryAccount: IRepositoryAccountOutputPort;

  private readonly validateUnlimitedAccountService: IValidateUnlimitedAccount;

  constructor() {
    this.featureToggle = new FeatureToggleService(new FeatureToggle());

    this.nigthTimeRequestRepository =
      new NightTimeTransactionLimitsRepository();
    this.transactionLimitsIndirectRepository =
      new TransactionLimitsIndirectRepository();
    this.settingsRepository = new SettingsRepository();
    this.repositoryAccount = new AccountRdsRepository();
    this.validateUnlimitedAccountService =
      new ValidateUnlimitedAccountService();

    this.createTransactionLimitsIndirectUseCase =
      new CreateTransactionLimitsIndirectUseCase(
        this.nigthTimeRequestRepository,
        this.transactionLimitsIndirectRepository,
        this.settingsRepository,
        this.repositoryAccount,
        this.validateUnlimitedAccountService
      );
  }

  getCreateTransactionLimitsIndirectUseCaseSingleton(): CreateTransactionLimitsIndirectUseCase {
    return this.createTransactionLimitsIndirectUseCase;
  }

  getFeatureToggleSingleton(): IFeatureToggleService {
    return this.featureToggle;
  }
}
