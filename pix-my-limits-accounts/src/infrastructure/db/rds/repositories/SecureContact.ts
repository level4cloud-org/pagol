import { Repository } from 'typeorm';
import { IRepositorySecureContactOutputPort } from '../../../../application/ports/output/IRepositorySecureContactOutputPort';
import { connectionSingleton } from '../config';
import SecureContactEntity from '../entities/secureContact.entity';

export class SecureContactRepository
  implements IRepositorySecureContactOutputPort
{
  private repository: Repository<SecureContactEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(SecureContactEntity);
  }

  async update(id: string, log: SecureContactEntity): Promise<void> {
    await this.initialize();
    this.repository.update(id, log);
  }

  async deleteById(id: string): Promise<void> {
    await this.initialize();
    this.repository.delete(id);
  }

  async findById(id: string): Promise<SecureContactEntity> {
    await this.initialize();
    let query = this.repository.createQueryBuilder('get-secure-contact-by-id');

    query = query.where({ id: `${id}` });

    const result = await query.getOne();
    return result;
  }

  async findAll(accountId: string): Promise<SecureContactEntity[]> {
    let result;

    await this.initialize();
    let query = this.repository.createQueryBuilder(
      'get-secure-contact-by-account'
    );
    try {
      query = query.where({
        accountId: `${accountId}`,
      });

      result = await query.getMany();
    } catch (error) {
      console.log(error);
    }
    return result;
  }

  async create(secureContact: SecureContactEntity): Promise<void> {
    await this.initialize();
    try {
      const contact = await this.repository.insert(secureContact);
      const id = contact.identifiers[0].id;
      return id;
    } catch (error) {
      console.log('Repository', error);
      throw new Error(error);
    }
  }
}
