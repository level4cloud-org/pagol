import { AccountTypeEnum } from 'src/application/enums/AccountTypeEnum';
import { PixKeyTypeEnum } from 'src/application/enums/PixKeyTypeEnum';
import { PixPaymentSourceEnum } from 'src/application/enums/PixPaymentSourceEnum';
import { SafeContactsStatusEnum } from 'src/application/enums/SafeContactsStatusEnum';
import { SecureContactLimits } from './SecureContactLimits';

export interface SecureContact {
  id?: string;
  name?: string;
  accountId: string;
  accountType: AccountTypeEnum;
  taxIdentifier: string;
  key?: string;
  bankAccountType?: string;
  account?: string;
  agency?: string;
  bankName?: string;
  paymentSource: PixPaymentSourceEnum;
  type: PixKeyTypeEnum;
  status: SafeContactsStatusEnum;
  createdAt?: Date;
  updatedAt?: Date;
  limits: SecureContactLimits;
}
