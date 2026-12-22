import { GetByIdSecureContactInputPort } from '../ports/input/GetByIdSecureContactInputPort';
import { SecureContact } from 'src/domain/entities/SecureContact';

export class GetByIdSecureContactManagerUseCase
  implements GetByIdSecureContactInputPort
{
  constructor(private secureContactRepository) {}

  async execute(id: string): Promise<SecureContact> {
    try {
      const result = await this.secureContactRepository.findById(id);
      return result;
    } catch (err) {
      console.log(err);
      throw new Error();
    }
  }
}
