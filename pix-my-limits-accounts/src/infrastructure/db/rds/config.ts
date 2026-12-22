// import { RDS } from '@aws-sdk/client-rds';
import * as fs from 'fs';
import { DataSource } from 'typeorm';

import { Signer } from '@aws-sdk/rds-signer';
import AccountEntity from './entities/account.entity';
import LogEntity from './entities/log.entity';
import NightTimeTransactionLimitsEntity from './entities/night-time-transaction-limits.entity';
import NightTimeChangeRequestEntity from './entities/nigth-time-change-request.entity';
import SecureContactEntity from './entities/secureContact.entity';
import SettingsEntity from './entities/settings.entity';
import TransactionLimitsBalanceEntity from './entities/transaction-limits-balance.entity';
import TransactionLimitsChangeRequestEntity from './entities/transction-limits-change-request.entity';
import TransactionLimitsIndirectEntity from './entities/transction-limits-indirect.entity';

class ConnectionSingleton {
  private static instance: ConnectionSingleton | null = null;

  private dataSource: DataSource | null = null;

  private signer: Signer | null = null;

  public static getInstance(): ConnectionSingleton {
    if (!ConnectionSingleton.instance) {
      ConnectionSingleton.instance = new ConnectionSingleton();
    }
    return ConnectionSingleton.instance;
  }

  private async getPassword() {
    if (!this.signer) {
      this.signer = new Signer({
        hostname: process.env.DB_PROXY_HOST,
        port: Number(process.env.DB_PROXY_PORT),
        username: process.env.DB_PROXY_USER,
        region: process.env.DB_PROXY_REGION,
        credentials: {
          secretAccessKey: process.env.SECRET_ACCESS_KEY,
          accessKeyId: process.env.ACCESS_KEY,
        },
      });
    }
    const token = await this.signer.getAuthToken();
    return token;
  }

  private readRdsCertificate(): string {
    return fs
      .readFileSync(`${process.cwd()}/src/certificates/rds-ca-2019-root.pem`)
      .toString();
  }

  private async connectDatabase(allEntities): Promise<void> {
    if (process.env.ENABLE_RDS_PROXY === 'true') {
      this.dataSource = new DataSource({
        type: 'postgres',
        uuidExtension: 'uuid-ossp',
        host: process.env.DB_PROXY_HOST,
        username: process.env.DB_PROXY_USER,
        database: process.env.DB_PROXY_NAME,
        port: Number(process.env.DB_PROXY_PORT),
        password: this.getPassword,
        entities: allEntities,
        ssl: {
          rejectUnauthorized: false,
          ca: this.readRdsCertificate(),
        },
        poolErrorHandler: (error: Error) => {
          throw error;
        },
      });
    } else {
      this.dataSource = new DataSource({
        type: 'postgres',
        uuidExtension: 'uuid-ossp',
        host: process.env.DB_HOST,
        username: process.env.DB_USER,
        database: process.env.DB_NAME,
        port: Number(process.env.DB_PORT),
        password: process.env.DB_PASS,
        entities: allEntities,
        ssl: {
          rejectUnauthorized: false,
          ca: this.readRdsCertificate(),
        },
        poolErrorHandler: (error: Error) => {
          console.log('[connect] poolErrorHandler: ', error);
          throw error;
        },
      });
    }
  }

  public async connect(): Promise<void> {
    const allEntities = [
      LogEntity,
      TransactionLimitsChangeRequestEntity,
      TransactionLimitsIndirectEntity,
      NightTimeTransactionLimitsEntity,
      SettingsEntity,
      TransactionLimitsBalanceEntity,
      NightTimeChangeRequestEntity,
      NightTimeTransactionLimitsEntity,
      SecureContactEntity,
      AccountEntity,
    ];
    try {
      await this.connectDatabase(allEntities);
      console.log('[connect] Connecting to database');
      await this.dataSource.initialize();
      console.log('[connect] Database connected');
    } catch (error) {
      throw error;
    }
  }

  public async getDataSource(): Promise<DataSource> {
    if (process.env.ENABLE_RDS_PROXY === 'true') {
      await ConnectionSingleton.instance.connect();
    }
    if (!this.dataSource && process.env.ENABLE_RDS_PROXY === 'false') {
      await ConnectionSingleton.instance.connect();
    }
    return this.dataSource;
  }
}
export const connectionSingleton = ConnectionSingleton.getInstance();
