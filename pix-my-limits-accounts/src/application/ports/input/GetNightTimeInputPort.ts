import { NightTimeTransactionLimit } from '../../../domain/entities/NightTimeTransactionLimit';

export interface GetNightTimeInputPort {
  execute(accountId: string): Promise<NightTimeTransactionLimit>;
}
