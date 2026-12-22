import featureFlag from '@libs/app-config';
import { IFeatureToggleInputPort } from '@application/ports/input/IFeatureToggleInputPort';
import { FeatureNamesTogglesEnum } from '@application/enums/FeatureToggleEnum';

const {
  AWS_APP_CONFIG_APPLICATION: application,
  AWS_APP_CONFIG_CONFIGURATION: configuration,
  AWS_APP_CONFIG_ENVIRONMENT: environment,
} = process.env;
export class FeatureToggle implements IFeatureToggleInputPort {
  async validateToggle(flag: FeatureNamesTogglesEnum): Promise<boolean> {
    return featureFlag(flag, application, configuration, environment);
  }
}
