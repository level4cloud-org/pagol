import { RequestBusinessRuleDataDto } from '@application/dtos/BusinessRulesDto';
import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import { CustomError } from '@libs/errors/custom-error';
import { instanceLogger, registerBusinessLog } from '@libs/logger-config';
import {
  ConfirmPinRule,
  initializeBusinessRules,
  runRules,
} from '@pagol/lib-business-rules';
import { IBusinessRulesService } from './ IBusinessRulesService';

export class BusinessRulesService implements IBusinessRulesService {
  private async init(): Promise<void> {
    await initializeBusinessRules({
      isRdsProxy: false,
      logger: {
        instanceLogger,
        isHttpLoggerCloudWatch: true,
        isHttpLoggerConsole: true,
      },
      params: {
        database: {
          DB_HOST: process.env.DB_HOST,
          DB_USER: process.env.DB_USER,
          DB_NAME: process.env.DB_NAME,
          DB_PORT: process.env.DB_PORT,
          DB_PASS: process.env.DB_PASS,
          DB_REGION: process.env.DB_REGION,
        },
        pinEncrypter: {
          PIN_ENCRYPTER_SECRET_PASSWORD:
            process.env.PIN_ENCRYPTER_SECRET_PASSWORD,
          PIN_ENCRYPTER_SECRET_PIN: process.env.PIN_ENCRYPTER_SECRET_PIN,
          PIN_ENCRYPTER_ITERATIONS: process.env.PIN_ENCRYPTER_ITERATIONS,
          PIN_ENCRYPTER_KEYLEN: process.env.PIN_ENCRYPTER_KEYLEN,
          PIN_ENCRYPTER_DIGEST: process.env.PIN_ENCRYPTER_DIGEST,
        },
        matera: {
          MATERA_BASE_URL: process.env.MATERA_BASE_URL,
          MATERA_API_ACCESS_KEY: process.env.MATERA_API_ACCESS_KEY,
          MATERA_SECRET_KEY: process.env.MATERA_SECRET_KEY,
        },
        databaseProxy: null,
      },
    });
  }

  async checkPin(data: RequestBusinessRuleDataDto): Promise<void> {
    try {
      await this.init();
      await runRules({
        data,
        rules: [new ConfirmPinRule()],
        isThrow: true,
      });
    } catch (error) {
      await registerBusinessLog({
        level: 'info',
        message: 'Assinatura eletrônica informada está inválida.',
        action: LogOperatorActionEnum.TRANSACTION_LIMITS_CHANGE_REQUEST,
        custom: error,
      });

      throw new CustomError(
        'Invalid PIN',
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.INVALID_PIN
      );
    }
  }
}
