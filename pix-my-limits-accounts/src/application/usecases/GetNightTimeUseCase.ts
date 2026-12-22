import { NightTimeTransactionLimit } from '../../domain/entities/NightTimeTransactionLimit';
import { registerApplicationLogError } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';
import { GetNightTimeInputPort } from '../ports/input/GetNightTimeInputPort';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '../ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';

export class GetNightTimeUseCase implements GetNightTimeInputPort {
  constructor(
    private nightTimeTransactionLimitsRepository: IRepositoryNightTimeTransactionLimitsOutputPort
  ) {}

  async execute(accountId: string): Promise<NightTimeTransactionLimit> {
    try {
      const result =
        await this.nightTimeTransactionLimitsRepository.getnightTime(accountId);
      return result;
    } catch (err) {
      registerApplicationLogError({
        message: `Error ao tentar obter horário noturno da conta.`,
        action: LogOperatorActionEnum.GET_BALANCE_BY_CONTACT_ERROR,
        logData: JSON.stringify(err),
      });
      throw err;
    }
  }
}
