import { GetByIdSecureContactInputPort } from 'src/application/ports/input';
import { IRepositoryOutputPort } from 'src/application/ports/output/IRepositoryOutputPort';
import { GetByIdSecureContactManagerUseCase } from 'src/application/usecases/GetByIdSecureContactManagerUseCase';
import { SecureContactRepository } from 'src/infrastructure/db/rds/repositories/SecureContact';

export class IoCCGetByIdSecureContactContainer {
  private secureContactRepository: IRepositoryOutputPort;

  private getByIdManagerUseCase: GetByIdSecureContactInputPort;

  constructor() {
    this.secureContactRepository = new SecureContactRepository();

    this.getByIdManagerUseCase = new GetByIdSecureContactManagerUseCase(
      this.secureContactRepository
    );
  }

  getByIdSecureContactUseCase(): GetByIdSecureContactInputPort {
    return this.getByIdManagerUseCase;
  }
}
