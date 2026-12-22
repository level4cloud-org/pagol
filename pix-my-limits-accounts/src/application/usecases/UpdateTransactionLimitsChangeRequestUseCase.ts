import { RequestStatus } from '@application/enums/RequestStatusEnum';
import { UpdateTransactionLimitsChangeRequestInputPort } from '@application/ports/input/UpdateTransactionLimitsChangeRequestInputPort';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { registerApplicationLogError } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';
export class UpdateTransactionLimitsChangeRequestUseCase
  implements UpdateTransactionLimitsChangeRequestInputPort
{
  constructor(
    private repositoryTransactionLimitsChangeRequest: IRepositoryTransactionLimitsChangeRequestOutputPort,
    private repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort
  ) {}

  async execute(limit = 10): Promise<void> {
    try {
      const items =
        await this.repositoryTransactionLimitsChangeRequest.findByStatusOpen(
          limit,
          RequestStatus.OPEN
        );
      for (const element of items) {
        await this.repositoryTransactionLimitsIndirect.updateByParameters(
          element.accountId,
          element.periodType,
          element.ownershipType,
          element.personType,
          element.secureContactId,
          { limit: element.limit }
        );
        element.status = RequestStatus.COMPLETED;
        await this.repositoryTransactionLimitsChangeRequest.update(
          element.id,
          element
        );
        registerApplicationLogError({
          message: `Realizando atualização no limite de transações ${limit} registros.`,
          action: LogOperatorActionEnum.NIGHT_TIME_PERIOD_JOB,
          logData: JSON.stringify(element),
          accountId: element.accountId,
        });
      }
    } catch (error) {
      throw new Error(error);
    }
  }
}
