import {
  AccountGenderRdsEnum,
  AccountOnboardStepsRdsEnum,
  AccountStatusRdsEnum,
  AccountTypeRdsEnum,
} from '../enums/AccountRdsEnum';
import BaseRdsEntity from './base.entity';

import { Column, Entity } from 'typeorm';

@Entity('account')
export default class AccountRdsEntity extends BaseRdsEntity {
  @Column({ type: 'varchar' })
  public name?: string;

  @Column({ type: 'varchar' })
  public taxIdentifier?: string;

  @Column({ type: 'varchar' })
  public email?: string;

  @Column({ type: 'varchar' })
  public cellphone?: string;

  @Column({ type: 'int4' })
  public status?: AccountStatusRdsEnum;

  @Column({ type: 'int4' })
  public previousStatus?: AccountStatusRdsEnum;

  @Column({ type: 'varchar' })
  public gender?: AccountGenderRdsEnum;

  @Column({ type: 'int4' })
  public type?: AccountTypeRdsEnum;

  @Column({ type: 'varchar' })
  public photoUrl?: string;

  @Column({ type: 'date' })
  public bornAt?: string;

  @Column({ type: 'varchar' })
  public motherName?: string;

  @Column({ type: 'varchar' })
  public fantasyName?: string;

  @Column({ type: 'varchar' })
  public businessRegistration?: string;

  @Column({ type: 'int4' })
  public companyType?: number;

  @Column({ type: 'varchar' })
  public cnae?: string;

  @Column({ type: 'int4' })
  public businessLine?: number;

  @Column({ type: 'int4' })
  public establishmentForm?: number;

  @Column({ type: 'int4' })
  public financialStatistic?: number;

  @Column({ type: 'int4' })
  public onboardSteps?: AccountOnboardStepsRdsEnum;

  @Column({ type: 'int4' })
  public income?: number;

  @Column({ type: 'int4' })
  public creationAttempts?: number;

  @Column({ type: 'boolean' })
  public isPep?: boolean;

  @Column({ type: 'varchar' })
  public pepOffice?: string;

  @Column({ type: 'varchar' })
  public pepAgency?: string;

  @Column({ type: 'date' })
  public pepStartDateExercise?: string;

  @Column({ type: 'boolean' })
  public isOfac?: boolean;

  @Column({ type: 'boolean' })
  public rated?: boolean;

  @Column({ type: 'varchar' })
  public termsOfUse?: string;

  @Column({ type: 'int4' })
  public dailyLimit?: number;

  @Column({ type: 'int4' })
  public dailyLimitSameOwnership?: number;

  @Column({ type: 'boolean' })
  public enabledIdentityServer?: boolean;

  @Column({ type: 'timestamptz' })
  public lastIncomeReportRequest?: Date;
}
