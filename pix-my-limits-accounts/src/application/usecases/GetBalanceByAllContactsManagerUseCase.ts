import { TransactionLimtsBalanceSecureContact } from 'src/domain/entities/TransactionLimtsBalanceSecureContact';
import { registerApplicationLogError } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';

export class GetBalanceByAllContactsManagerUseCase {
  constructor(private transactionBalanceRepository) {}

  async execute(
    secureContactId: string[],
    personType: number[]
  ): Promise<TransactionLimtsBalanceSecureContact[]> {
    try {
      const result = await this.transactionBalanceRepository.findAll(
        secureContactId,
        personType
      );
      return result;
    } catch (err) {
      registerApplicationLogError({
        message: `Error ao tentar obter balance do contato seguro.`,
        action: LogOperatorActionEnum.GET_BALANCE_BY_ALL_CONTACTS_ERROR,
        logData: JSON.stringify(err),
      });
      throw err;
    }
  }
}
