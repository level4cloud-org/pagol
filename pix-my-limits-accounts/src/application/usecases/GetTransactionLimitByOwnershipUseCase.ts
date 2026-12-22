import {
  OwnershipType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { GetTransactionLimitByOwnershipInputPort } from '@application/ports/input/GetTransactionLimitByOwnershipInputPort';
import { IRepositorySettingsOutputPort } from '@application/ports/output/IRepositorySettingsOutputPort';
import { IRepositoryTransactionLimitsIndirectOutputPort } from '@application/ports/output/IRepositoryTransactionLimitsIndirectOutputPort';
import { SETTINGS_KEYS } from '@libs/constants';

export class GetTransactionLimitByOwnershipUseCase
  implements GetTransactionLimitByOwnershipInputPort
{
  constructor(
    private repository: IRepositoryTransactionLimitsIndirectOutputPort,
    private repositorySettings: IRepositorySettingsOutputPort
  ) {}

  async execute(
    accountId: string,
    ownershipType: OwnershipType,
    personType: PersonType
  ) {
    try {
      console.log('UseCase:', ownershipType, 'personType:', personType);
      const settings = await this.repositorySettings.find(SETTINGS_KEYS);
      const transactionLimitsIndirect =
        await this.repository.findByAccountIdByOwnership(
          accountId,
          ownershipType,
          personType
        );
      return { transactionLimitsIndirect, settings };
    } catch (err) {
      throw new Error(err);
    }
  }
}
