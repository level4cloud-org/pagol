import { AccountEntity } from '@domain/entities/AccountEntity';

export interface IValidateUnlimitedAccount {
  execute(account: AccountEntity): Promise<void>;
}
