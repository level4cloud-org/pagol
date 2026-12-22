import { AccountEntity } from '@domain/entities/AccountEntity';

export interface IRepositoryAccountOutputPort {
  findOneById(accountId: string): Promise<AccountEntity>;
  findOneAbleById(accountId: string): Promise<AccountEntity>;
  findOneByTaxIdentifier(taxIdentifier: string): Promise<AccountEntity>;
}
