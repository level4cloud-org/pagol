import { CreateTransactionLimitsBalanceInputPort } from '@application/ports/input/CreateTransactionLimitsBalanceInputPort';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '@application/ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { IRepositoryTransactionLimitsBalanceOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsBalanceOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { CreateTransactionLimitsBalanceUseCase } from '@application/usecases/CreateTransactionLimitsBalanceUseCase';
import { NightTimeTransactionLimitsRepository } from '@infra/db/rds/repositories/night-time-transaction-limits';
import { TransactionLimitsBalanceRepository } from '@infra/db/rds/repositories/transaction-limits-balance';
import { TransactionLimitsIndirectRepository } from '@infra/db/rds/repositories/transction-limits-indirect';

export class IoCCreateTransactionLimitBalanceContainer {
  private repositoryNightTimeTransactionLimits: IRepositoryNightTimeTransactionLimitsOutputPort;

  private repositoryTransactionLimitsBalance: IRepositoryTransactionLimitsBalanceOutputPort;

  private repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort;

  private createTransactionLimitsBalanceUseCase: CreateTransactionLimitsBalanceInputPort;

  constructor() {
    this.repositoryNightTimeTransactionLimits =
      new NightTimeTransactionLimitsRepository();
    this.repositoryTransactionLimitsBalance =
      new TransactionLimitsBalanceRepository();
    this.repositoryTransactionLimitsIndirect =
      new TransactionLimitsIndirectRepository();

    this.createTransactionLimitsBalanceUseCase =
      new CreateTransactionLimitsBalanceUseCase(
        this.repositoryTransactionLimitsBalance,
        this.repositoryNightTimeTransactionLimits,
        this.repositoryTransactionLimitsIndirect
      );
  }

  getCreateTransactionLimitsBalanceUseCase(): CreateTransactionLimitsBalanceInputPort {
    return this.createTransactionLimitsBalanceUseCase;
  }
}
