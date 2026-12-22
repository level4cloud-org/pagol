import { TransactionLimtsBalanceSecureContact } from 'src/domain/entities/TransactionLimtsBalanceSecureContact';

export interface GetByAccountBalanceInputPort {
  execute(
    secureContactId: string,
    personType: number
  ): Promise<TransactionLimtsBalanceSecureContact[]>;
}
