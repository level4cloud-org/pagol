import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import {
  IRepositoryTransactionLimitsBalanceOutputPort,
  TransactionLimitBalanceVerify,
} from '@application/ports/output/IRepositoryTransactionLimitsBalanceOutputPort';
import { TransactionLimitsBalance } from '@domain/entities/TransactionLimitsBalance';
import { Repository } from 'typeorm';

export class TransactionLimitsBalanceRepository
  implements IRepositoryTransactionLimitsBalanceOutputPort
{
  private repository: Repository<TransactionLimitsBalance>;

  private async initialize(): Promise<void> {
    // const conn = await connectionSingleton.getDataSource();
    // this.repository = conn.getRepository(TransactionLimitsBalance);
  }

  async create(entity: TransactionLimitsBalance): Promise<void> {
    await this.initialize();
    await this.repository.save(entity);
  }

  async find(
    accountId: string,
    periodType: PeriodType,
    ownershipType: OwnershipType,
    personType?: PersonType
  ): Promise<TransactionLimitBalanceVerify> {
    await this.initialize();
    // const start = new Date().setHours(0, 0, 0);
    // const end = new Date().setHours(23, 59, 59, 999);
    //this.repository.query()
    const query = this.repository
      .createQueryBuilder('tli')
      .addSelect([
        'tli.id',
        'tli.limit',
        'tli.accountId',
        'tli.personType',
        'tli.periodType',
      ])
      .addSelect(
        '(tli."limit" - (SELECT SUM(tlb.value) FROM public.transaction_limits_balance tlb WHERE DATE(tlb."createdAt") = CURRENT_DATE AND tlb."transactionIndirectId" = tli.id))',
        'available'
      )
      .addSelect(
        '(SELECT coalesce(SUM(tlb."value")) FROM public.transaction_limits_balance tlb WHERE DATE(tlb."createdAt") = CURRENT_DATE AND tlb."transactionIndirectId" = tli.id)',
        'currentValue'
      )
      .where(
        'tli."accountId" = :accountId and tli."periodType" = :periodType and tli."ownershipType" = :ownershipType',
        { accountId, periodType, ownershipType }
      );

    if (personType) {
      query.andWhere('tli."personType" = :personType ', { personType });
    }

    return query.getOne() as unknown as TransactionLimitBalanceVerify;
  }
}
