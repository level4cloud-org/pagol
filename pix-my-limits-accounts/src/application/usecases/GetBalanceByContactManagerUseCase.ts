import { TransactionLimtsBalanceSecureContact } from 'src/domain/entities/TransactionLimtsBalanceSecureContact';
import { registerApplicationLogError } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';
import { GetByAccountBalanceInputPort } from '../ports/input/GetByAccountBalanceInputPort';

export class GetBalanceByContactManagerUseCase
  implements GetByAccountBalanceInputPort
{
  constructor(private transactionBalanceRepository) {}

  async execute(
    secureContactId: string,
    personType: number
  ): Promise<TransactionLimtsBalanceSecureContact[]> {
    try {
      const result = await this.transactionBalanceRepository.find(
        secureContactId,
        personType
      );
      return result;
    } catch (err) {
      registerApplicationLogError({
        message: `Error ao tentar obter balance do contato seguro.`,
        action: LogOperatorActionEnum.GET_BALANCE_BY_CONTACT_ERROR,
        logData: JSON.stringify(err),
      });
      throw err;
    }
  }
}
