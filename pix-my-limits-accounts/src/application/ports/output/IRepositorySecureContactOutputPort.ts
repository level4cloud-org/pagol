import SecureContactEntity from '../../../infrastructure/db/rds/entities/secureContact.entity';
export interface IRepositorySecureContactOutputPort {
  update(id: string, log: SecureContactEntity): Promise<void>;
  deleteById(id: string): Promise<void>;
  findById(id: string): Promise<SecureContactEntity>;
  findAll(accountId: string): Promise<SecureContactEntity[]>;
  create(secureContact: SecureContactEntity): Promise<void>;
}
