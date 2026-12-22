import { GetTransactionLimitInputPort } from '@application/ports/input/GetTransactionLimitInputPort';
import { IRepositorySettingsOutputPort } from '@application/ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { SETTINGS_KEYS } from '@libs/constants';
import { registerApplicationLogError } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';

export class GetTransactionLimitUseCase
  implements GetTransactionLimitInputPort
{
  constructor(
    private repository: IRepositoryTransactionLimitsIndirectOutputPort,
    private repositorySettings: IRepositorySettingsOutputPort
  ) {}

  async execute(id: string) {
    try {
      const settings = await this.repositorySettings.find(SETTINGS_KEYS);
      const transactionLimitsIndirect =
        await this.repository.findByAccountId(id);
      return { transactionLimitsIndirect, settings };
    } catch (err) {
      registerApplicationLogError({
        message: `Error ao tentar obter dados de limites da transação.`,
        action: LogOperatorActionEnum.GET_TRANSACTION_LIMIT_ERROR,
        logData: JSON.stringify(err),
      });
      throw err;
    }
  }
}
