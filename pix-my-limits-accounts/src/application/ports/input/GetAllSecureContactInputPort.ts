import { SecureContact } from 'src/domain/entities/SecureContact';

export interface GetAllSecureContactInputPort {
  execute(accountId: string): Promise<SecureContact[]>;
}
