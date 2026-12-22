import { HttpCode } from '@application/enums/HTTPCodeEnum';
import { OwnershipType } from '@application/enums/TransactionLimitsEnum';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import TransactionLimitsChangeRequestEntity from '@infra/db/rds/entities/transction-limits-change-request.entity';
import { CustomError } from '@libs/errors/custom-error';
import { RequestStatus } from '../../application/enums/RequestStatusEnum';
import { PixLimitTableService } from './PixLimitTable.service';
import { TransactionLimitsIndirect } from './TransactionLimitIndirect.interface';

export class TransactionLimitIndirectOtherOwnership
  implements TransactionLimitsIndirect
{
  constructor(
    private readonly transactionLimitsIndirectRepo: IRepositoryTransactionLimitsIndirectOutputPort,
    private readonly transactionLimitsChangeRequestRepo: IRepositoryTransactionLimitsChangeRequestOutputPort,
    private readonly pixLimitTableService: PixLimitTableService
  ) {}

  async execute(
    transctions: TransactionLimitsChangeRequestEntity
  ): Promise<void> {
    const person = transctions.personType ? transctions.personType : null;
    const secureContact = transctions.secureContactId
      ? transctions.secureContactId
      : null;
    const transactionLimit =
      await this.transactionLimitsIndirectRepo.findByAccountIdAndTypes(
        transctions.accountId,
        transctions.periodType,
        OwnershipType.OTHER_OWNERSHIP,
        person,
        secureContact
      );
    if (!transactionLimit) {
      throw new CustomError(
        'Transaction limit not found',
        HttpCode.NOT_FOUND,
        'NotFound'
      );
    }
    if (transctions.limit === transactionLimit?.limit) {
      throw new CustomError(
        'Transaction limit is the equal',
        HttpCode.UNPROCESSABLE_CONTENT,
        'UnprocessableContent'
      );
    }

    let status = await this.pixLimitTableService.validateLimit(
      transctions.limit,
      OwnershipType.OTHER_OWNERSHIP,
      transctions.periodType,
      transctions.personType
    );

    const oldLimit = transactionLimit.limit;
    //If transaction limit is less than change transaction limit
    if (transctions.limit < transactionLimit.limit) {
      transactionLimit.limit = transctions.limit;
      await this.transactionLimitsIndirectRepo.updateById(
        transactionLimit.id,
        transactionLimit
      );
      status = RequestStatus.COMPLETED;
    }

    await this.transactionLimitsChangeRequestRepo.create({
      accountId: transactionLimit.accountId,
      limit: transctions.limit,
      ownershipType: OwnershipType.OTHER_OWNERSHIP,
      periodType: transactionLimit.periodType,
      status: status,
      personType: transactionLimit.personType,
      oldLimit: oldLimit,
    });
  }
}
