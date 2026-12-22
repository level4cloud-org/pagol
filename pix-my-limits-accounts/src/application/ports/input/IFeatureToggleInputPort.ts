export interface IFeatureToggleInputPort {
  validateToggle(flag: string): Promise<boolean>;
}
