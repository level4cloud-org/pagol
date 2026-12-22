import { GetAllSecureContactInputPort } from 'src/application/ports/input';
import { IRepositorySecureContactOutputPort } from 'src/application/ports/output/IRepositorySecureContactOutputPort';
import { GetAllSecureContactManagerUseCase } from 'src/application/usecases/GetAllSecureContactManagerUseCase';
import { SecureContactRepository } from 'src/infrastructure/db/rds/repositories/SecureContact';

export class IoCCGetAllSecureContactContainer {
  private secureContactRepository: IRepositorySecureContactOutputPort;

  private getLogAllManagerUseCase: GetAllSecureContactInputPort;

  constructor() {
    this.secureContactRepository = new SecureContactRepository();

    this.getLogAllManagerUseCase = new GetAllSecureContactManagerUseCase(
      this.secureContactRepository
    );
  }

  getAllSecureContactUseCase(): GetAllSecureContactInputPort {
    return this.getLogAllManagerUseCase;
  }
}
