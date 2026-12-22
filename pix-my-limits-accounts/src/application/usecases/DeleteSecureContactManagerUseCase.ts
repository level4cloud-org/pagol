import { registerApplicationLogError } from '../../libs/logger-config';
import { DeleteSecureContactInputPort } from '../ports/input/DeleteSecureContactInputPort';

export class DeleteSecureContactManagerUseCase
  implements DeleteSecureContactInputPort
{
  constructor(private secureContactRepository) {}

  async execute(id: string): Promise<void> {
    try {
      await this.secureContactRepository.deleteById(id);
    } catch (err) {
      registerApplicationLogError(err);
      throw err;
    }
  }
}
