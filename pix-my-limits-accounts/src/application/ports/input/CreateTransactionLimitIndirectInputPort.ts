import { CreateTransactionLimitIndirectDto } from '../../dtos/CreateTransactionLimitIndirectDto';
export interface CreateTransactionLimitIndirectInputPort {
  execute(body: CreateTransactionLimitIndirectDto): Promise<void>;
}
