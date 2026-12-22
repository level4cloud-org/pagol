import { IRepositorySecureContactBalanceOutputPort } from 'src/application/ports/output/IRepositorySecureContactBalanceOutputPort';
import { GetBalanceByAllContactsManagerUseCase } from 'src/application/usecases/GetBalanceByAllContactsManagerUseCase';
import { TransactionLimitsBalanceSecureContactRepository } from 'src/infrastructure/db/rds/repositories/TransactionLimitsBalanceSecureContact';

export class IoCCGetAllTransactionSecureContactContainer {
  private transactionLimitSecureContactRepository: IRepositorySecureContactBalanceOutputPort;

  private getSecureContactAllBalanceManagerUseCase: GetBalanceByAllContactsManagerUseCase;

  constructor() {
    this.transactionLimitSecureContactRepository =
      new TransactionLimitsBalanceSecureContactRepository();

    this.getSecureContactAllBalanceManagerUseCase =
      new GetBalanceByAllContactsManagerUseCase(
        this.transactionLimitSecureContactRepository
      );
  }

  getBalanceManagerUseCase(): GetBalanceByAllContactsManagerUseCase {
    return this.getSecureContactAllBalanceManagerUseCase;
  }
}
