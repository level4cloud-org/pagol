import { CustomError } from '@libs/errors/custom-error';
import { SETTINGS_KEYS } from '../../libs/constants';
import { CreateTransactionLimitIndirectDto } from '../dtos/CreateTransactionLimitIndirectDto';
import { CreateTransactionLimitIndirectInputPort } from '../ports/input/CreateTransactionLimitIndirectInputPort';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '../ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { IRepositorySettingsOutputPort } from '../ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '../ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import {
  RequestRegisterAppLog,
  registerApplicationLogError,
  registerApplicationLogInfo,
} from '@libs/logger-config';
import { IRepositoryAccountOutputPort } from '@application/ports/output/IRepositoryAccountOutputPort';
import { IValidateUnlimitedAccount } from '@domain/services/account/ValidateUnlimitedAccount/IValidateUnlimitedAccount';

export class CreateTransactionLimitsIndirectUseCase
  implements CreateTransactionLimitIndirectInputPort
{
  constructor(
    private readonly repositoryNightTimeTransactionLimits: IRepositoryNightTimeTransactionLimitsOutputPort,
    private readonly repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort,
    private readonly repositorySettings: IRepositorySettingsOutputPort,
    private readonly repositoryAccount: IRepositoryAccountOutputPort,
    private readonly validateUnlimitedAccountService: IValidateUnlimitedAccount
  ) {}

  async execute(body: CreateTransactionLimitIndirectDto): Promise<void> {
    const logAction = LogOperatorActionEnum.NIGHT_TIME_PERIOD;
    const prefixMessage = '[USE CASE CREATE TRANSACTION LIMIT INDIRECT]';
    const logAppData: RequestRegisterAppLog = {
      action: logAction,
      logData: body,
      accountId: body.accountId,
      message:
        'Iniciando busca dos dados da conta para validações do caso de uso CreateTransactionLimitsIndirectUseCase.',
    };

    registerApplicationLogInfo(logAppData);

    const { accountId } = body;

    if (!accountId) {
      registerApplicationLogError({
        ...logAppData,
        message: `${prefixMessage} Erro ao tentar criar limites transacionais para conta ${accountId}: Parâmetro accountId não foi informado`,
      });

      throw new CustomError(
        'AccountId is required',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.PIX_LIMIT_ACCOUNTID_IS_REQUIRED
      );
    }

    const [account, limits] = await Promise.all([
      this.repositoryAccount.findOneAbleById(accountId),
      this.repositorySettings.find(SETTINGS_KEYS),
    ]);

    await this.validateUnlimitedAccountService.execute(account);

    const limitsObject = {};

    for (const value of limits) {
      limitsObject[value.key] = value.value;
    }

    try {
      const exist =
        await this.repositoryNightTimeTransactionLimits.getnightTime(accountId);

      if (!exist) {
        await this.repositoryNightTimeTransactionLimits.create({
          accountId,
          period: 1,
        });
      }

      await this.repositoryTransactionLimitsIndirect.onboardingPixIndirect(
        accountId,
        limitsObject
      );
    } catch (err) {
      throw new Error(err);
    }

    registerApplicationLogInfo({
      ...logAppData,
      message: `${prefixMessage} Limites transacionais do pix para conta ${accountId} criados com sucesso`,
    });
  }
}
