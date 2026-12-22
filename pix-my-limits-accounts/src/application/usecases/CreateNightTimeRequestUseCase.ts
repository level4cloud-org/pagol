import { NightTimeChangeRequestDto } from '@application/dtos/NightTimeChangeRequestDto';
import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { RequestStatus } from '@application/enums/RequestStatusEnum';
import { CreateNightTimeRequestInputPort } from '@application/ports/input/CreateNightTimeRequestInputPort';
import { IRepositoryOutputPortNightTimeRequest } from '@application/ports/output/IRepositoryOutputPortNightTimeRequest';
import { IBusinessRulesService } from '@domain/services/BusinessRules/ IBusinessRulesService';
import NightTimeChangeRequestEntity from '@infra/db/rds/entities/nigth-time-change-request.entity';
import { CustomError } from '@libs/errors/custom-error';
import { registerApplicationLogInfo } from '../../libs/logger-config';
import { LogOperatorActionEnum } from '../enums/LogOperatorEnum';
export class CreateNightTimeRequestUseCase
  implements CreateNightTimeRequestInputPort
{
  constructor(
    private nightTimeRequestRepository: IRepositoryOutputPortNightTimeRequest,
    private readonly businessRulesService: IBusinessRulesService
  ) {}

  async execute(body: NightTimeChangeRequestDto): Promise<void> {
    const {
      accountId,
      requestId,
      deviceId,
      paymentAccountId,
      userId,
      authenticate,
      period,
    } = body;

    await this.businessRulesService.checkPin({
      accountId,
      deviceId,
      requestId,
      paymentAccountId,
      userId,
      authenticate,
    });

    const exist =
      await this.nightTimeRequestRepository.findByAccountId(accountId);
    if (exist.length)
      throw new CustomError(
        'Already exist request this accoutId',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.PIX_LIMIT_ALREADY_EXIST_REQUEST_THIS_ACCOUTID
      );
    const nightTimeChangeRequest: NightTimeChangeRequestEntity = {
      accountId,
      period,
      status: RequestStatus.OPEN,
    };
    await this.nightTimeRequestRepository.create(nightTimeChangeRequest);
    registerApplicationLogInfo({
      message: 'Realizando atualização no horário noturno.',
      action: LogOperatorActionEnum.NIGHT_TIME_PERIOD_JOB,
      logData: JSON.stringify(nightTimeChangeRequest),
      accountId: accountId,
    });
  }
}
