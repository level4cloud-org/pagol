import { GetByAccountBalanceInputPort } from 'src/application/ports/input/GetByAccountBalanceInputPort';
import { IRepositorySecureContactBalanceOutputPort } from 'src/application/ports/output/IRepositorySecureContactBalanceOutputPort';
import { GetBalanceByContactManagerUseCase } from 'src/application/usecases/GetBalanceByContactManagerUseCase';
import { TransactionLimitsBalanceSecureContactRepository } from 'src/infrastructure/db/rds/repositories/TransactionLimitsBalanceSecureContact';

export class IoCCGetTransactionSecureContactContainer {
  private transactionLimitSecureContactRepository: IRepositorySecureContactBalanceOutputPort;

  private getSecureContactBalanceManagerUseCase: GetByAccountBalanceInputPort;

  constructor() {
    this.transactionLimitSecureContactRepository =
      new TransactionLimitsBalanceSecureContactRepository();

    this.getSecureContactBalanceManagerUseCase =
      new GetBalanceByContactManagerUseCase(
        this.transactionLimitSecureContactRepository
      );
  }

  getBalanceManagerUseCase(): GetByAccountBalanceInputPort {
    return this.getSecureContactBalanceManagerUseCase;
  }
}
