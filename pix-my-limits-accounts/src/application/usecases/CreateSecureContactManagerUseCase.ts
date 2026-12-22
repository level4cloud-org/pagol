import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import TransactionLimitsIndirectEntity from '@infra/db/rds/entities/transction-limits-indirect.entity';
import { STATUS_CODES } from 'http';
import { SecureContact } from 'src/domain/entities/SecureContact';
import { QueryFailedError } from 'typeorm';
import { CustomError } from '../../libs/errors/custom-error';
import { registerApplicationLogInfo } from '../../libs/logger-config';
import { HttpCode, HttpErrorKeys } from '../enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';
import { CreateSecureContactInputPort } from '../ports/input/CreatSecureContactInputPort';
import { IRepositorySettingsOutputPort } from '../ports/output/IRepositorySettingsOutputPort';

export class CreateSecureContactManagerUseCase
  implements CreateSecureContactInputPort
{
  constructor(
    private secureContactRepository,
    private repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort,
    private repositorySetting: IRepositorySettingsOutputPort
  ) {}

  async execute(body: SecureContact): Promise<SecureContact> {
    try {
      const limits = await this.repositorySetting.find([
        'TRANSACTION_CONTACT_PF_DAY_VALUE',
        'TRANSACTION_CONTACT_PJ_DAY_VALUE',
        'TRANSACTION_CONTACT_PF_NIGHT_VALUE',
        'TRANSACTION_CONTACT_PJ_NIGHT_VALUE',
        'TRANSACTION_CONTACT_PF_NIGHT_LIMIT',
        'TRANSACTION_CONTACT_PJ_NIGHT_LIMIT',
        'TRANSACTION_CONTACT_PF_DAY_LIMIT',
        'TRANSACTION_CONTACT_PJ_DAY_LIMIT',
      ]);

      const personType =
        body.taxIdentifier.length > 11 ? PersonType.LEGAL : PersonType.PERSON;

      const limitsValues = {
        TRANSACTION_CONTACT_PF_DAY_VALUE: 0,
        TRANSACTION_CONTACT_PJ_DAY_VALUE: 0,
        TRANSACTION_CONTACT_PF_NIGHT_VALUE: 0,
        TRANSACTION_CONTACT_PJ_NIGHT_VALUE: 0,
        TRANSACTION_CONTACT_PF_NIGHT_LIMIT: 0,
        TRANSACTION_CONTACT_PJ_NIGHT_LIMIT: 0,
        TRANSACTION_CONTACT_PF_DAY_LIMIT: 0,
        TRANSACTION_CONTACT_PJ_DAY_LIMIT: 0,
      };
      for (const item of limits) {
        limitsValues[item.key] = parseFloat(item.value);
      }
      const secureContact: SecureContact = { ...body };
      const id = await this.secureContactRepository.create(secureContact);
      const limitIndirect: TransactionLimitsIndirectEntity = {
        accountId: body.accountId,
        periodType: PeriodType.DAILY,
        limit:
          personType === PersonType.LEGAL
            ? limitsValues.TRANSACTION_CONTACT_PJ_DAY_VALUE
            : limitsValues.TRANSACTION_CONTACT_PF_DAY_VALUE,
        ownershipType: OwnershipType.SAFE_CONTACTS,
        personType: personType,
        secureContactId: id,
      };

      const limitIndirectNight: TransactionLimitsIndirectEntity = {
        accountId: body.accountId,
        periodType: PeriodType.NIGHTLY,
        limit:
          personType === PersonType.LEGAL
            ? limitsValues.TRANSACTION_CONTACT_PJ_NIGHT_VALUE
            : limitsValues.TRANSACTION_CONTACT_PF_NIGHT_VALUE,
        ownershipType: OwnershipType.SAFE_CONTACTS,
        personType: personType,
        secureContactId: id,
      };

      const maxDaily =
        personType === PersonType.LEGAL
          ? limitsValues.TRANSACTION_CONTACT_PJ_DAY_LIMIT
          : limitsValues.TRANSACTION_CONTACT_PF_DAY_LIMIT;

      const maxNight =
        personType === PersonType.LEGAL
          ? limitsValues.TRANSACTION_CONTACT_PJ_NIGHT_LIMIT
          : limitsValues.TRANSACTION_CONTACT_PF_NIGHT_LIMIT;

      await this.repositoryTransactionLimitsIndirect.create(limitIndirect);
      await this.repositoryTransactionLimitsIndirect.create(limitIndirectNight);
      const limitsSecureContact = {
        daily: {
          isUnderAnalysis: false,
          available: limitIndirect.limit,
          current: limitIndirect.limit,
          max: maxDaily,
        },
        nightly: {
          isUnderAnalysis: false,
          available: limitIndirectNight.limit,
          current: limitIndirectNight.limit,
          max: maxNight,
        },
      };

      const data = { ...body, limits: limitsSecureContact };
      registerApplicationLogInfo({
        message: 'Realizando criação do contato seguro.',
        action: LogOperatorActionEnum.CREATE_SECURE_CONTACT,
        logData: JSON.stringify(data),
        accountId: body.accountId,
      });
      return data;
    } catch (error) {
      if (error instanceof QueryFailedError) {
        throw new CustomError(
          'Security contact already exists',
          HttpCode.UNPROCESSABLE_CONTENT,
          STATUS_CODES[HttpCode.UNPROCESSABLE_CONTENT],
          HttpErrorKeys.PIX_LIMIT_ERROR_CREATING_SECURE_CONTACT
        );
      } else {
        throw new CustomError(
          'Error creating secure contact',
          HttpCode.UNPROCESSABLE_CONTENT,
          STATUS_CODES[HttpCode.UNPROCESSABLE_CONTENT],
          HttpErrorKeys.PIX_LIMIT_ERROR_CREATING_SECURE_CONTACT
        );
      }
    }
  }
}
