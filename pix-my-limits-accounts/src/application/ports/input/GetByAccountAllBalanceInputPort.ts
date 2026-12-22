import { TransactionLimtsBalanceSecureContact } from 'src/domain/entities/TransactionLimtsBalanceSecureContact';

export interface GetByAccountAllBalanceInputPort {
  execute(
    secureContactId: string[],
    personType: number[]
  ): Promise<TransactionLimtsBalanceSecureContact[]>;
}
