import { IValidateUnlimitedAccount } from './IValidateUnlimitedAccount';
import { AccountEntity } from '@domain/entities/AccountEntity';
import { AccountStatusEnum } from '@application/enums/AccountEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import {
  registerBusinessLog,
  RequestRegisterBussinessLog,
} from '@libs/logger-config';
import { CustomError } from '@libs/errors/custom-error';
import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';

export class ValidateUnlimitedAccountService
  implements IValidateUnlimitedAccount
{
  async execute(account: AccountEntity): Promise<void> {
    const logData: RequestRegisterBussinessLog = {
      level: 'info',
      action: LogOperatorActionEnum.NIGHT_TIME_PERIOD,
      custom: { data: JSON.stringify(account) },
      accountId: account?.id,
      taxIdentifier: account?.taxIdentifier,
      message: 'Realizando a validação se conta informada é ilimitada.',
    };

    await registerBusinessLog({ ...logData });

    if (!account) {
      await registerBusinessLog({
        ...logData,
        level: 'error',
        message:
          'Houve um erro na validação se conta é ilimitada: Conta não encontrada.',
      });

      throw new CustomError(
        'Account not found',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.ACCOUNT_NOT_FOUND
      );
    }

    if (account.deletedAt !== null) {
      await registerBusinessLog({
        ...logData,
        level: 'error',
        message:
          'Houve um erro na validação se conta é ilimitada: Registro da conta está deletado.',
      });

      throw new CustomError(
        'Account not found',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.ACCOUNT_NOT_FOUND
      );
    }

    if (account?.status !== AccountStatusEnum.UNLIMITED_APPROVED) {
      await registerBusinessLog({
        ...logData,
        level: 'error',
        message:
          'Houve um erro na validação se conta é ilimitada: Conta com status diferente de ilimitada.',
      });

      throw new CustomError(
        'Account not found',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.ACCOUNT_IS_NOT_UNLIMITED
      );
    }

    await registerBusinessLog({
      ...logData,
      message: 'Sucesso na validação se conta informada é ilimitada.',
    });
  }
}
