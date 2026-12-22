import { TransactionLimitsBalanceDto } from '../../domain/entities/TransactionLimitsBalance';
import { CustomError } from '../../libs/errors/custom-error';
import { HttpCode, HttpErrorKeys } from '../enums/HTTPCodeEnum';
import { CreateTransactionLimitsBalanceInputPort } from '../ports/input/CreateTransactionLimitsBalanceInputPort';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '../ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { IRepositoryTransactionLimitsBalanceOutputPort } from '../ports/output/IRepositoryTransactionLimitsBalanceOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '../ports/output/IRepositoryTransactionLimitsIndirectOutputPort';

export class CreateTransactionLimitsBalanceUseCase
  implements CreateTransactionLimitsBalanceInputPort
{
  constructor(
    private repositoryTransactionLimitsBalance: IRepositoryTransactionLimitsBalanceOutputPort,
    private repositoryNightTimeTransactionLimits: IRepositoryNightTimeTransactionLimitsOutputPort,
    private repositoryTransactionLimitsIndirect: IRepositoryTransactionLimitsIndirectOutputPort
  ) {}

  async execute(body: TransactionLimitsBalanceDto): Promise<void> {
    const transactionLimitsBalance: TransactionLimitsBalanceDto = {
      ...body,
    };
    const startNightly =
      await this.repositoryNightTimeTransactionLimits.getnightTime(
        transactionLimitsBalance.accountId
      );
    if (!startNightly) {
      throw new CustomError(
        'Error to get nightly start period',
        HttpCode.INTERNAL_SERVER_ERROR,
        'InternalServerError',
        HttpErrorKeys.PIX_LIMIT_GET_NIGHTLY_START_PERIOD
      );
    }
    const today = new Date(
      new Date().toLocaleString('en-US', { timeZone: 'America/Sao_Paulo' })
    );
    const periodType = startNightly.period < today.getHours() ? 1 : 2;
    const transactionLimitsIndirect =
      await this.repositoryTransactionLimitsIndirect.findByAccountIdAndTypes(
        transactionLimitsBalance.accountId,
        periodType,
        transactionLimitsBalance.ownershipType,
        transactionLimitsBalance.personType
      );
    await this.repositoryTransactionLimitsBalance.create({
      transactionIndirectId: transactionLimitsIndirect.id,
      value: transactionLimitsBalance.value,
    });
  }
}
