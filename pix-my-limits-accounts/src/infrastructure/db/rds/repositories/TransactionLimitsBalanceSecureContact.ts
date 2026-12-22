import { TransactionLimtsBalanceSecureContact } from 'src/domain/entities/TransactionLimtsBalanceSecureContact';
import { Repository } from 'typeorm';
import { registerApplicationLogError } from '../../../../libs/logger-config';
import { connectionSingleton } from '../config';
import TransactionLimitBalanceSecureContactEntity from '../entities/transactionLimitBalanceSecureContact.entity';

export class TransactionLimitsBalanceSecureContactRepository {
  private repository: Repository<TransactionLimitBalanceSecureContactEntity>;

  private async initialize(): Promise<void> {
    const conn = await connectionSingleton.getDataSource();
    this.repository = conn.getRepository(
      TransactionLimitBalanceSecureContactEntity
    );
  }

  async find(
    secureContactId: string,
    personType: number
  ): Promise<TransactionLimtsBalanceSecureContact[]> {
    let result;
    let query;
    await this.initialize();
    try {
      if (secureContactId) {
        query = this.repository.query(
          `SELECT 
                tli."accountId", tli."periodType", 
                COALESCE(tli."limit", 0) as "limitAnalysis", 
                  COALESCE(tli."limit", 0) as limit,
                  tli."secureContactId",
                  CASE 
                    WHEN 
                    trlcr."status" IN (0,2) 
                    THEN true 
                    ELSE false 
                END as "analysis"
                FROM 
                  public."transaction-limits-indirect" tli
                LEFT JOIN public."transation-limits-change-request" trlcr ON 
                  (trlcr."secureContactId" = tli."secureContactId" AND 
                  trlcr."periodType" = tli."periodType" AND 
                  trlcr.status in (0,2) AND 
                  trlcr."accountId" = tli."accountId" and
                  trlcr."personType" = tli."personType")
                WHERE 
                  tli."personType" IN (${personType}) and
                  tli."secureContactId" = '${secureContactId}' and
                  tli."ownershipType" = 4`
        );
      }
      result = await query;
    } catch (error) {
      registerApplicationLogError(error);
      throw error;
    }
    return result;
  }

  async findAll(
    secureContactId: string[],
    personType: number[]
  ): Promise<TransactionLimtsBalanceSecureContact[]> {
    let result;
    let query;
    await this.initialize();
    try {
      if (secureContactId) {
        const ids = secureContactId.map((element) => `'${element}'`).join(', ');
        query = this.repository.query(
          `SELECT 
                tli."accountId", tli."periodType", 
                COALESCE(tli."limit", 0) as "limitAnalysis", 
                  COALESCE(tli."limit", 0) as limit,
                  tli."secureContactId",
                  CASE 
                    WHEN 
                    trlcr."status" IN (0,2) 
                    THEN true 
                    ELSE false 
                END as "analysis"
                FROM 
                  public."transaction-limits-indirect" tli
                LEFT JOIN public."transation-limits-change-request" trlcr ON 
                  (trlcr."secureContactId" = tli."secureContactId" AND 
                  trlcr."periodType" = tli."periodType" AND 
                  trlcr.status in (0,2) AND 
                  trlcr."accountId" = tli."accountId" and
                  trlcr."personType" = tli."personType")
                WHERE 
                  tli."personType" IN (${personType}) and
                  tli."secureContactId" IN (${ids}) and
                  tli."ownershipType" = 4`
        );
      }
      result = await query;
    } catch (error) {
      registerApplicationLogError(error);
      throw error;
    }
    return result;
  }
}
