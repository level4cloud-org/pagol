import { GetNightTimeInputPort } from '../../../../application/ports/input/GetNightTimeInputPort';
import { IRepositoryNightTimeTransactionLimitsOutputPort } from '../../../../application/ports/output/IRepositoryNightTimeTransactionLimitsOutputPort';
import { GetNightTimeUseCase } from '../../../../application/usecases/GetNightTimeUseCase';
import { NightTimeTransactionLimitsRepository } from '../../../db/rds/repositories/night-time-transaction-limits';

export class IoCCGetNightTimeContainer {
  private repository: IRepositoryNightTimeTransactionLimitsOutputPort;

  private getNightTime: GetNightTimeInputPort;

  constructor() {
    this.repository = new NightTimeTransactionLimitsRepository();

    this.getNightTime = new GetNightTimeUseCase(this.repository);
  }

  getNightTimeUseCase(): GetNightTimeInputPort {
    return this.getNightTime;
  }
}
