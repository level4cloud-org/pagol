import { SecureContact } from 'src/domain/entities/SecureContact';

export interface CreateSecureContactInputPort {
  execute(bodyLog: SecureContact): Promise<SecureContact>;
}
