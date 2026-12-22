import { RequestBusinessRuleDataDto } from '@application/dtos/BusinessRulesDto';

export interface IBusinessRulesService {
  checkPin(data: RequestBusinessRuleDataDto): Promise<void>;
}
