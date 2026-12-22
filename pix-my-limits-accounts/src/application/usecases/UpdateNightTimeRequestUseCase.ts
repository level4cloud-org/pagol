import { RequestStatus } from '@application/enums/RequestStatusEnum';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '@application/ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { IRepositoryOutputPortNightTimeRequest } from '@application/ports/output/IRepositoryOutputPortNightTimeRequest';
import { registerApplicationLogInfo } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';
export class UpdateNightTimeRequestUseCase
  implements UpdateNightTimeRequestUseCase
{
  constructor(
    private nightTimeRequestRepository: IRepositoryOutputPortNightTimeRequest,
    private nightTimeTransactionLimitsRepository: IRepositoryNightTimeTransactionLimitsOutputPort
  ) {}

  async execute(limit = 10): Promise<void> {
    try {
      const items =
        await this.nightTimeRequestRepository.findNightTimeChangeOpen(limit);
      for (const element of items) {
        await this.nightTimeTransactionLimitsRepository.updateByAccountId(
          element.accountId,
          {
            period: element.period,
          }
        );
        element.status = RequestStatus.COMPLETED;
        await this.nightTimeRequestRepository.update(element.id, element);
        registerApplicationLogInfo({
          message: `Realizando atualização no horário noturno de ${limit} registros.`,
          action: LogOperatorActionEnum.NIGHT_TIME_PERIOD_JOB,
          logData: JSON.stringify(element),
          accountId: element.accountId,
        });
      }
    } catch (error) {
      registerApplicationLogInfo({
        message: `Error ao tentar realizando atualização no horário noturno.`,
        action: LogOperatorActionEnum.NIGHT_TIME_PERIOD_JOB,
        logData: JSON.stringify(error),
      });
      throw error;
    }
  }
}
