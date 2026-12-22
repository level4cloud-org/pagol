import { TransactionLimtsBalanceSecureContact } from '../../../domain/entities/TransactionLimtsBalanceSecureContact';
export interface IRepositorySecureContactBalanceOutputPort {
  find(
    secureContactId: string,
    personType: number
  ): Promise<TransactionLimtsBalanceSecureContact[]>;
  findAll(
    secureContactId: string[],
    personType: number[]
  ): Promise<TransactionLimtsBalanceSecureContact[]>;
}
