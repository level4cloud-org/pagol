import { SecureContact } from 'src/domain/entities/SecureContact';

export interface GetByIdSecureContactInputPort {
  execute(id: string): Promise<SecureContact>;
}
