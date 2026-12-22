/* eslint-disable @typescript-eslint/no-non-null-assertion */
import { AccountStatusEnum } from 'src/application/enums/AccountEnum';
import { AccountStatusRdsEnum } from '../enums/AccountRdsEnum';
import { AccountEntity } from 'src/domain/entities/AccountEntity';
import AccountRdsEntity from '../entities/account.entity';

export const AccountStatusRdsMapper: Map<
  AccountStatusRdsEnum,
  AccountStatusEnum
> = new Map<AccountStatusRdsEnum, AccountStatusEnum>([
  [AccountStatusRdsEnum.APPROVED, AccountStatusEnum.UNLIMITED_APPROVED],
  [AccountStatusRdsEnum.REPROVED, AccountStatusEnum.UNLIMITED_REPROVED],
  [AccountStatusRdsEnum.BLOCKED, AccountStatusEnum.UNLIMITED_BLOCKED],
  [AccountStatusRdsEnum.CANCELED, AccountStatusEnum.CANCELED],
  [AccountStatusRdsEnum.REJECTED, AccountStatusEnum.UNLIMITED_REJECTED],
  [
    AccountStatusRdsEnum.PENDING_CREATE_COREBANK_CONFIRM,
    AccountStatusEnum.PENDING_CREATE_COREBANK_CONFIRM,
  ],
  [
    AccountStatusRdsEnum.PENDING_CREATE_COREBANK,
    AccountStatusEnum.PENDING_CREATE_COREBANK,
  ],
  [
    AccountStatusRdsEnum.PENDING_MANUAL_APPROVAL,
    AccountStatusEnum.PENDING_MANUAL_APPROVAL,
  ],
  [AccountStatusRdsEnum.PRE_REGISTRATION, AccountStatusEnum.PRE_REGISTRATION],
  [
    AccountStatusRdsEnum.PENDING_BGC_RESTRICTED_LIST_APPROVAL,
    AccountStatusEnum.PENDING_BGC_RESTRICTED_LIST_APPROVAL,
  ],
  [AccountStatusRdsEnum.APPROVED_ORDINARY, AccountStatusEnum.APPROVED_ORDINARY],
  [
    AccountStatusRdsEnum.PENDING_BGC_KYC_APPROVAL,
    AccountStatusEnum.PENDING_BGC_KYC_APPROVAL,
  ],
  [AccountStatusRdsEnum.REJECTED_ORDINARY, AccountStatusEnum.REJECTED_ORDINARY],
  [AccountStatusRdsEnum.BGC_CONTESTED, AccountStatusEnum.BGC_CONTESTED],
  [AccountStatusRdsEnum.ERROR_TO_CREATE, AccountStatusEnum.ERROR_TO_CREATE],
]);

export function mapperAccountEntity(account: AccountRdsEntity): AccountEntity {
  if (!account) {
    return undefined;
  }

  const mappedAccount: AccountEntity = {
    id: account.id,
    name: account.name!,
    taxIdentifier: account.taxIdentifier!,
    email: account.email!,
    cellphone: account.cellphone!,
    status: AccountStatusRdsMapper.get(account.status!),
    previousStatus: account.previousStatus!,
    type: account.type!,
    bornAt: account.bornAt!.toString(),
    gender: account.gender,
    photoUrl: account.photoUrl,
    motherName: account.motherName,
    fantasyName: account.fantasyName,
    businessRegistration: account.businessRegistration,
    companyType: account.companyType,
    cnae: account.cnae,
    businessLine: account.businessLine,
    establishmentForm: account.establishmentForm,
    financialStatistic: account.financialStatistic,
    onboardSteps: account.onboardSteps,
    income: account.income,
    creationAttempts: account.creationAttempts,
    isPep: account.isPep,
    pepOffice: account.pepOffice,
    pepAgency: account.pepAgency,
    pepStartDateExercise: account.pepStartDateExercise?.toString(),
    isOfac: account.isOfac,
    rated: account.rated,
    termsOfUse: account.termsOfUse,
    dailyLimit: account.dailyLimit,
    dailyLimitSameOwnership: account.dailyLimitSameOwnership,
    enabledIdentityServer: account.enabledIdentityServer,
    lastIncomeReportRequest: account.lastIncomeReportRequest,
    createdBy: account.createdBy,
    createdAt: account.createdAt,
    updatedBy: account.updatedBy,
    updatedAt: account.updatedAt,
    deletedBy: account.deletedBy,
    deletedAt: account.deletedAt,
  };

  return mappedAccount;
}
