import { DeleteSecureContactInputPort } from 'src/application/ports/input';
import { IRepositoryOutputPort } from 'src/application/ports/output/IRepositoryOutputPort';
import { DeleteSecureContactManagerUseCase } from 'src/application/usecases/DeleteSecureContactManagerUseCase';
import { SecureContactRepository } from 'src/infrastructure/db/rds/repositories/SecureContact';

export class IoCCDeleteSecureContactContainer {
  private secureContactRepository: IRepositoryOutputPort;

  private deleteManagerUseCase: DeleteSecureContactInputPort;

  constructor() {
    this.secureContactRepository = new SecureContactRepository();

    this.deleteManagerUseCase = new DeleteSecureContactManagerUseCase(
      this.secureContactRepository
    );
  }

  deleteSecureContactUseCase(): DeleteSecureContactInputPort {
    return this.deleteManagerUseCase;
  }
}
