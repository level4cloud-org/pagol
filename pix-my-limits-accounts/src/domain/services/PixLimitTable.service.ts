import { HttpCode, HttpErrorKeys } from '@application/enums/HTTPCodeEnum';
import { RequestStatus } from '@application/enums/RequestStatusEnum';
import {
  OwnershipType,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { IRepositorySettingsOutputPort } from '@application/ports/output/IRepositorySettingsOutputPort';
import { SETTINGS_KEYS_OBJECT } from '@libs/constants';
import { CustomError } from '@libs/errors/custom-error';

export class PixLimitTableService {
  constructor(
    private readonly settingsRepository: IRepositorySettingsOutputPort
  ) {}

  async validateLimit(
    value: number,
    ownershipType: OwnershipType,
    periodType: PeriodType,
    personType: PersonType
  ): Promise<RequestStatus> {
    const limitTableValue = personType
      ? SETTINGS_KEYS_OBJECT[OwnershipType[ownershipType]][
          PersonType[personType]
        ][PeriodType[periodType]]
      : SETTINGS_KEYS_OBJECT[OwnershipType[ownershipType]][
          PeriodType[periodType]
        ];

    const data = await this.settingsRepository.find([
      limitTableValue.value,
      limitTableValue.min,
      limitTableValue.max,
    ]);
    const limitValue = {
      min: 0,
      max: 0,
      value: 0,
    };
    for (const item of data) {
      if (item?.key.includes('_MIN')) limitValue.min = Number(item.value);
      if (item?.key.includes('_LIMIT')) limitValue.max = Number(item.value);
      if (item?.key.includes('_VALUE')) limitValue.value = Number(item.value);
    }

    if (value < limitValue?.min) {
      throw new CustomError(
        `Valor invalido precisa ser maior que ${limitValue.min}`,
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.PIX_LIMIT_BAD_REQUEST
      );
    }

    if (value > limitValue?.max) {
      throw new CustomError(
        `Valor invalido precisa ser menor que ${limitValue.max}`,
        HttpCode.BAD_REQUEST,
        'BadRequest',
        HttpErrorKeys.PIX_LIMIT_BAD_REQUEST
      );
    }

    if (value <= limitValue?.value) {
      return RequestStatus.OPEN;
    }
    return RequestStatus.REVIEW;
  }
}
