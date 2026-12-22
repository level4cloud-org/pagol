import { HttpCode } from '@application/enums/HTTPCodeEnum';
import { OwnershipType } from '@application/enums/TransactionLimitsEnum';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import TransactionLimitsChangeRequestEntity from '@infra/db/rds/entities/transction-limits-change-request.entity';
import { CustomError } from '@libs/errors/custom-error';
import { RequestStatus } from '../../application/enums/RequestStatusEnum';
import { PixLimitTableService } from './PixLimitTable.service';
import { TransactionLimitsIndirect } from './TransactionLimitIndirect.interface';

export class TransactionLimitIndirectSafeContacts
  implements TransactionLimitsIndirect
{
  constructor(
    private readonly transactionLimitsIndirectRepo: IRepositoryTransactionLimitsIndirectOutputPort,
    // private readonly transactionLimitsSecureContactRepo: IRepositoryTransactionLimitsSecureContactOutputPort,
    private readonly transactionLimitsChangeRequestRepo: IRepositoryTransactionLimitsChangeRequestOutputPort,
    private readonly pixLimitTableService: PixLimitTableService
  ) {}

  async execute(
    transactions: TransactionLimitsChangeRequestEntity
  ): Promise<void> {
    const transactionLimit =
      await this.transactionLimitsIndirectRepo.findByAccountIdAndTypes(
        transactions.accountId,
        transactions.periodType,
        OwnershipType.SAFE_CONTACTS,
        transactions.personType,
        transactions.secureContactId
      );
    if (!transactionLimit) {
      throw new CustomError(
        'Transaction limit not found',
        HttpCode.NOT_FOUND,
        'NotFound'
      );
    }
    if (transactions.limit === transactionLimit?.limit) {
      throw new CustomError(
        'Transaction limit is the equal',
        HttpCode.UNPROCESSABLE_CONTENT,
        'UnprocessableContent'
      );
    }

    let status = await this.pixLimitTableService.validateLimit(
      transactions.limit,
      OwnershipType.SAFE_CONTACTS,
      transactionLimit.periodType,
      transactionLimit.personType
    );

    const oldLimit = transactionLimit.limit;
    //If transaction limit is less than change transaction limit
    if (transactions.limit < transactionLimit.limit && transactions.limit > 0) {
      transactionLimit.limit = transactions.limit;
      await this.transactionLimitsIndirectRepo.updateById(
        transactionLimit.id,
        transactionLimit
      );
      status = RequestStatus.COMPLETED;
    }

    await this.transactionLimitsChangeRequestRepo.create({
      accountId: transactionLimit.accountId,
      limit: transactions.limit,
      ownershipType: OwnershipType.SAFE_CONTACTS,
      periodType: transactionLimit.periodType,
      status: status,
      personType: transactionLimit.personType,
      secureContactId: transactionLimit.secureContactId,
      oldLimit: oldLimit,
    });
  }
}
