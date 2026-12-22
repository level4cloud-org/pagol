import { FeatureToggle } from '@infra/featureToggle/FeatureToggle';

import { IFeatureToggleService } from './IFeatureToggleService';
import { FeatureNamesTogglesEnum } from '@application/enums/FeatureToggleEnum';
import { LogOperatorActionEnum } from '@application/enums/LogOperatorEnum';
import { registerBusinessLog } from '@libs/logger-config';
import { CustomError } from '@libs/errors/custom-error';
import { HttpCode } from '@application/enums/HTTPCodeEnum';

export class FeatureToggleService implements IFeatureToggleService {
  constructor(private readonly featureToggleInstance: FeatureToggle) {}

  async checkIfPixIsBlocked(): Promise<void> {
    const isPixBlocked = await this.featureToggleInstance.validateToggle(
      FeatureNamesTogglesEnum.BLOCK_ACCOUNT_PIX
    );

    if (isPixBlocked) {
      await registerBusinessLog({
        level: 'info',
        message: 'Feature Pix bloqueada.',
        action: LogOperatorActionEnum.MY_LIMITS_ACCOUNT_INDIRECT_PIX,
      });

      throw new CustomError(
        'Serviço indisponível',
        HttpCode.FEATURE_UNAVAILABLE,
        'BadRequest'
      );
    }
  }
}
