import { PixKeyTypeEnum } from 'src/application/enums/PixKeyTypeEnum';
import { PixPaymentSourceEnum } from 'src/application/enums/PixPaymentSourceEnum';
import { SafeContactsStatusEnum } from 'src/application/enums/SafeContactsStatusEnum';
import { SecureContact } from 'src/domain/entities/SecureContact';
import { SecureContactLimits } from 'src/domain/entities/SecureContactLimits';
import { Column, Entity } from 'typeorm';
import { AccountTypeEnum } from '../../../../application/enums/AccountTypeEnum';
import BaseEntity from './base.entity';

@Entity('secure-contact')
export default class SecureContactEntity
  extends BaseEntity
  implements SecureContact
{
  accountType: AccountTypeEnum;

  @Column({ type: 'varchar' })
  public name?: string;

  @Column({ type: 'uuid' })
  public accountId: string;

  @Column({ type: 'varchar' })
  public bankAccountType: string;

  @Column({ type: 'varchar' })
  public bankName: string;

  @Column({ type: 'varchar' })
  public account: string;

  @Column({ type: 'varchar' })
  public agency: string;

  @Column({ type: 'varchar' })
  public taxIdentifier: string;

  @Column({ type: 'varchar' })
  public key: string;

  @Column({ type: 'int', enum: PixPaymentSourceEnum })
  public paymentSource: PixPaymentSourceEnum;

  @Column({ type: 'int', enum: PixKeyTypeEnum })
  public type: PixKeyTypeEnum;

  @Column({ type: 'int' })
  status: SafeContactsStatusEnum;

  limits: SecureContactLimits;
}
