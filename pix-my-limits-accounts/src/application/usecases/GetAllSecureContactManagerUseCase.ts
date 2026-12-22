import { SecureContact } from 'src/domain/entities/SecureContact';
import { GetAllSecureContactInputPort } from '../ports/input/GetAllSecureContactInputPort';

export class GetAllSecureContactManagerUseCase
  implements GetAllSecureContactInputPort
{
  constructor(private secureContactRepository) {}

  async execute(accountId: string): Promise<SecureContact[]> {
    try {
      const result = await this.secureContactRepository.findAll(accountId);
      return result;
    } catch (err) {
      console.log(err);
      throw new Error(err);
    }
  }
}
