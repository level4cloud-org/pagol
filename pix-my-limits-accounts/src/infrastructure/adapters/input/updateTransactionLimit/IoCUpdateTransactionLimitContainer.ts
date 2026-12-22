import { UpdateTransactionLimitsChangeRequestInputPort } from '../../../../application/ports/input/UpdateTransactionLimitsChangeRequestInputPort';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '../../../../application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '../../../../application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { UpdateTransactionLimitsChangeRequestUseCase } from '../../../../application/usecases/UpdateTransactionLimitsChangeRequestUseCase';
import { TransactionLimitsChangeRequestRepository } from '../../../db/rds/repositories/transction-limits-change-request';
import { TransactionLimitsIndirectRepository } from '../../../db/rds/repositories/transction-limits-indirect';

export class IoCUpdateTransactionLimitContainer {
  private repositoryTransactionLimitsChangeRequest: IRepositoryTransactionLimitsChangeRequestOutputPort;

  private repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort;

  private updateTransactionLimitsChangeRequestUseCase: UpdateTransactionLimitsChangeRequestInputPort;

  constructor() {
    this.repositoryTransactionLimitsChangeRequest =
      new TransactionLimitsChangeRequestRepository();
    this.repositoryTransactionLimitsIndirect =
      new TransactionLimitsIndirectRepository();
    this.updateTransactionLimitsChangeRequestUseCase =
      new UpdateTransactionLimitsChangeRequestUseCase(
        this.repositoryTransactionLimitsChangeRequest,
        this.repositoryTransactionLimitsIndirect
      );
  }

  getUpdateTransactionLimitsChangeRequestUseCase(): UpdateTransactionLimitsChangeRequestInputPort {
    return this.updateTransactionLimitsChangeRequestUseCase;
  }
}
