import { CreateTransactionLimitsChangeRequestInputPort } from '@application/ports/input/CreateTransactionLimitsChangeRequestInputPort';
import { IRepositorySettingsOutputPort } from '@application/ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { CreateTransactionLimitsChangeRequestUseCase } from '@application/usecases/CreateTransactionLimitsChangeRequestUseCase';
import { BusinessRulesService } from '@domain/services/BusinessRules/ BusinessRulesService';
import { IBusinessRulesService } from '@domain/services/BusinessRules/ IBusinessRulesService';
import { PixLimitTableService } from '@domain/services/PixLimitTable.service';
import { TransactionLimitIndirectOtherOwnership } from '@domain/services/TransactionLimitIndirectOtherOwnership.service';
import { TransactionLimitIndirectSafeContacts } from '@domain/services/TransactionLimitIndirectSafeContacts.service';
import { TransactionLimitsIndirectSameOwnership } from '@domain/services/TransactionLimitIndirectSameOwnership.service';
import { TransactionLimitIndirectWithdrawChange } from '@domain/services/TransactionLimitIndirectWithdrawChange.service';
import { SettingsRepository } from '@infra/db/rds/repositories/settings';
import { TransactionLimitsChangeRequestRepository } from '@infra/db/rds/repositories/transction-limits-change-request';
import { TransactionLimitsIndirectRepository } from '@infra/db/rds/repositories/transction-limits-indirect';

export class IoCCreateTransactionLimitChangeRequestContainer {
  private repositoryTransactionLimitsChangeRequest: IRepositoryTransactionLimitsChangeRequestOutputPort;

  private repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort;

  private pixLimitTableService: PixLimitTableService;

  private transactionLimitsIndirectSameOwnership: TransactionLimitsIndirectSameOwnership;

  private transactionLimitIndirectOtherOwnership: TransactionLimitIndirectOtherOwnership;

  private transactionLimitIndirectWithdrawChange: TransactionLimitIndirectWithdrawChange;

  private transactionLimitIndirectSafeContacts: TransactionLimitIndirectSafeContacts;

  private repositorySettings: IRepositorySettingsOutputPort;

  private createTransactionLimitsChangeRequestUseCase: CreateTransactionLimitsChangeRequestInputPort;

  private readonly businessRulesService: IBusinessRulesService;

  constructor() {
    this.repositoryTransactionLimitsChangeRequest =
      new TransactionLimitsChangeRequestRepository();
    this.repositoryTransactionLimitsIndirect =
      new TransactionLimitsIndirectRepository();
    this.repositorySettings = new SettingsRepository();
    this.pixLimitTableService = new PixLimitTableService(
      this.repositorySettings
    );
    this.transactionLimitsIndirectSameOwnership =
      new TransactionLimitsIndirectSameOwnership(
        this.repositoryTransactionLimitsIndirect,
        this.repositoryTransactionLimitsChangeRequest,
        this.pixLimitTableService
      );
    this.transactionLimitIndirectOtherOwnership =
      new TransactionLimitIndirectOtherOwnership(
        this.repositoryTransactionLimitsIndirect,
        this.repositoryTransactionLimitsChangeRequest,
        this.pixLimitTableService
      );
    this.transactionLimitIndirectWithdrawChange =
      new TransactionLimitIndirectWithdrawChange(
        this.repositoryTransactionLimitsIndirect,
        this.repositoryTransactionLimitsChangeRequest,
        this.pixLimitTableService
      );
    this.transactionLimitIndirectSafeContacts =
      new TransactionLimitIndirectSafeContacts(
        this.repositoryTransactionLimitsIndirect,
        this.repositoryTransactionLimitsChangeRequest,
        this.pixLimitTableService
      );
    this.businessRulesService = new BusinessRulesService();
    this.createTransactionLimitsChangeRequestUseCase =
      new CreateTransactionLimitsChangeRequestUseCase(
        this.repositoryTransactionLimitsChangeRequest,
        this.transactionLimitsIndirectSameOwnership,
        this.transactionLimitIndirectOtherOwnership,
        this.transactionLimitIndirectWithdrawChange,
        this.transactionLimitIndirectSafeContacts,
        this.businessRulesService
      );
  }

  getCreateTransactionLimitsChangeRequestUseCase(): CreateTransactionLimitsChangeRequestInputPort {
    return this.createTransactionLimitsChangeRequestUseCase;
  }
}
