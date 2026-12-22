import { TransactionLimitsChangeRequestDto } from '@application/dtos/TransactionLimitsChangeRequestDto';
import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { RequestStatus } from '@application/enums/RequestStatusEnum';
import { OwnershipType } from '@application/enums/TransactionLimitsEnum';
import { CreateTransactionLimitsChangeRequestInputPort } from '@application/ports/input/CreateTransactionLimitsChangeRequestInputPort';
import { IRepositoryTransactionLimitsChangeRequestOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsChangeRequestOutputPort';
import { IBusinessRulesService } from '@domain/services/BusinessRules/ IBusinessRulesService';
import { TransactionLimitIndirectOtherOwnership } from '@domain/services/TransactionLimitIndirectOtherOwnership.service';
import { TransactionLimitIndirectSafeContacts } from '@domain/services/TransactionLimitIndirectSafeContacts.service';
import { TransactionLimitsIndirectSameOwnership } from '@domain/services/TransactionLimitIndirectSameOwnership.service';
import { TransactionLimitIndirectWithdrawChange } from '@domain/services/TransactionLimitIndirectWithdrawChange.service';
import { CustomError } from '@libs/errors/custom-error';
import TransactionLimitsChangeRequestEntity from '../../infrastructure/db/rds/entities/transction-limits-change-request.entity';

export class CreateTransactionLimitsChangeRequestUseCase
  implements CreateTransactionLimitsChangeRequestInputPort
{
  constructor(
    private repository: IRepositoryTransactionLimitsChangeRequestOutputPort,
    private ownerShipService: TransactionLimitsIndirectSameOwnership,
    private otherOwnershipService: TransactionLimitIndirectOtherOwnership,
    private withdrawChangeService: TransactionLimitIndirectWithdrawChange,
    private safeContactsService: TransactionLimitIndirectSafeContacts,
    private readonly businessRulesService: IBusinessRulesService
  ) {}

  async execute(body: TransactionLimitsChangeRequestDto): Promise<void> {
    const {
      accountId,
      authenticate,
      deviceId,
      requestId,
      userId,
      limit,
      ownershipType,
      periodType,
      personType,
      secureContactId,
      paymentAccountId,
    } = body;

    await this.businessRulesService.checkPin({
      accountId,
      deviceId,
      requestId,
      paymentAccountId,
      userId,
      authenticate,
    });

    const exist = await this.repository.findByAccountIdAndTypesAndStatus(
      accountId,
      periodType,
      ownershipType,
      [RequestStatus.OPEN, RequestStatus.REVIEW],
      personType,
      secureContactId
    );

    if (exist.length)
      throw new CustomError(
        'Already exist request this accoutId',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.PIX_LIMIT_BAD_REQUEST
      );
    const transactionLimitsChangeRequest: TransactionLimitsChangeRequestEntity =
      {
        accountId,
        periodType,
        limit,
        ownershipType,
        personType,
        status: null,
        oldLimit: 0,
        secureContactId,
      };

    switch (transactionLimitsChangeRequest.ownershipType) {
      case OwnershipType.SAME_OWNERSHIP: {
        await this.ownerShipService.execute(transactionLimitsChangeRequest);
        break;
      }
      case OwnershipType.OTHER_OWNERSHIP: {
        await this.otherOwnershipService.execute(
          transactionLimitsChangeRequest
        );
        break;
      }
      case OwnershipType.SAFE_CONTACTS: {
        await this.safeContactsService.execute(transactionLimitsChangeRequest);
        break;
      }
      case OwnershipType.WITHDRAW_CHANGE: {
        await this.withdrawChangeService.execute(
          transactionLimitsChangeRequest
        );
        break;
      }
    }
  }
}
