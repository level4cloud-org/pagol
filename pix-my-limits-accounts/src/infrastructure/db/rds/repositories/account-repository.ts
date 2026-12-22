import { AccountEntity } from '@domain/entities/AccountEntity';
import { In, IsNull, Not, Repository } from 'typeorm';
import AccountRdsEntity from '../entities/account.entity';
import { mapperAccountEntity } from '../mappers/AccountRdsMapper';
import { connectionSingleton } from '../config';
import { AccountStatusRdsEnum } from '../enums/AccountRdsEnum';
import { IRepositoryAccountOutputPort } from '@application/ports/output/IRepositoryAccountOutputPort';

export class AccountRdsRepository implements IRepositoryAccountOutputPort {
  private repository: Repository<AccountRdsEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(AccountRdsEntity);
  }

  async findOneAbleById(accountId: string): Promise<AccountEntity> {
    await this.initialize();

    const account: AccountRdsEntity = await this.repository.findOne({
      where: {
        id: accountId,
        status: Not(
          In([
            AccountStatusRdsEnum.PRE_REGISTRATION,
            AccountStatusRdsEnum.PENDING_BGC_RESTRICTED_LIST_APPROVAL,
            AccountStatusRdsEnum.BGC_CONTESTED,
            AccountStatusRdsEnum.REJECTED_ORDINARY,
            AccountStatusRdsEnum.PENDING_CREATE_COREBANK,
            AccountStatusRdsEnum.PENDING_CREATE_COREBANK_CONFIRM,
            AccountStatusRdsEnum.ERROR_TO_CREATE,
            AccountStatusRdsEnum.CANCELED,
          ])
        ),
        deletedAt: IsNull(),
      },
    });

    return mapperAccountEntity(account);
  }

  async findOneById(accountId: string): Promise<AccountEntity> {
    await this.initialize();
    const account: AccountRdsEntity = await this.repository.findOneBy({
      id: accountId,
      deletedAt: IsNull(),
    });

    return mapperAccountEntity(account);
  }

  async findOneByTaxIdentifier(taxIdentifier: string): Promise<AccountEntity> {
    await this.initialize();
    const account: AccountRdsEntity = await this.repository.findOneBy({
      taxIdentifier,
      deletedAt: IsNull(),
    });

    return mapperAccountEntity(account);
  }
}
