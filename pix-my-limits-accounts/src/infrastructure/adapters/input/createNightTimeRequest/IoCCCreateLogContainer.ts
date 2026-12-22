import { CreateNightTimeRequestInputPort } from '@application/ports/input/CreateNightTimeRequestInputPort';
import { IRepositoryOutputPortNightTimeRequest } from '@application/ports/output/IRepositoryOutputPortNightTimeRequest';
import { CreateNightTimeRequestUseCase } from '@application/usecases/CreateNightTimeRequestUseCase';
import { BusinessRulesService } from '@domain/services/BusinessRules/ BusinessRulesService';
import { IBusinessRulesService } from '@domain/services/BusinessRules/ IBusinessRulesService';
import { NightTimeRequestRepository } from '@infra/db/rds/repositories/nigth-time-change-request';

export class IoCCreateLogContainer {
  private nigthTimeRequestRepository: IRepositoryOutputPortNightTimeRequest;

  private createNightTimeRequestUseCase: CreateNightTimeRequestInputPort;

  private readonly businessRulesService: IBusinessRulesService;

  constructor() {
    this.nigthTimeRequestRepository = new NightTimeRequestRepository();
    this.businessRulesService = new BusinessRulesService();

    this.createNightTimeRequestUseCase = new CreateNightTimeRequestUseCase(
      this.nigthTimeRequestRepository,
      this.businessRulesService
    );
  }

  getCreateNightTimeRequestUseCase(): CreateNightTimeRequestInputPort {
    return this.createNightTimeRequestUseCase;
  }
}
