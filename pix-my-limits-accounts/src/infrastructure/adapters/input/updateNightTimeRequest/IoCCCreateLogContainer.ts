import { UpdateNightTimeRequestInputPort } from '@application/ports/input/UpdateNightTimeRequestInputPort';
import { IRepositoryOutputPortNightTimeRequest } from '@application/ports/output/IRepositoryOutputPortNightTimeRequest';
import { UpdateNightTimeRequestUseCase } from '@application/usecases/UpdateNightTimeRequestUseCase';
import { NightTimeTransactionLimitsRepository } from '@infra/db/rds/repositories/night-time-transaction-limits';
import { NightTimeRequestRepository } from '@infra/db/rds/repositories/nigth-time-change-request';
export class IoCCreateLogContainer {
  private nigthTimeRequestRepository: IRepositoryOutputPortNightTimeRequest;

  private updateNightTimeRequestUseCase: UpdateNightTimeRequestInputPort;

  private nigthTimeRepository: NightTimeTransactionLimitsRepository;

  constructor() {
    this.nigthTimeRequestRepository = new NightTimeRequestRepository();
    this.nigthTimeRepository = new NightTimeTransactionLimitsRepository();
    this.updateNightTimeRequestUseCase = new UpdateNightTimeRequestUseCase(
      this.nigthTimeRequestRepository,
      this.nigthTimeRepository
    );
  }

  getUpdateNightTimeRequestUseCase(): UpdateNightTimeRequestInputPort {
    return this.updateNightTimeRequestUseCase;
  }
}
