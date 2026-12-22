import {
  OwnershipType,
  OwnershipTypeMapper,
  PeriodType,
  PersonType,
} from '@application/enums/TransactionLimitsEnum';
import { SETTINGS_KEYS_OBJECT } from '@libs/constants';

export const PixLimitMapper = (items) => {
  const { transactionLimitsIndirect, settings } = items;
  const settingsMap = new Map<string, number>();

  for (const s of settings) {
    settingsMap.set(s.key, s.value);
  }
  const result = {};

  if (transactionLimitsIndirect.length) {
    Object.assign(result, {
      nightlyTimeType: transactionLimitsIndirect[0].period,
      nightlyTimeIsUnderAnalysis:
        transactionLimitsIndirect[0].NightTimeIsUnderAnalysis > 0,
    });
    for (const item of transactionLimitsIndirect) {
      const newItem = {
        ownership: OwnershipTypeMapper[item.ownershipType],
        periodType: PeriodType[item.periodType].toLowerCase(),
        current: item.limit,
      };
      const limitTableValue = item.personType
        ? SETTINGS_KEYS_OBJECT[OwnershipType[item.ownershipType]][
            PersonType[item.personType]
          ][PeriodType[item.periodType]]
        : SETTINGS_KEYS_OBJECT[OwnershipType[item.ownershipType]][
            PeriodType[item.periodType]
          ];

      if (!result[newItem.ownership]) {
        result[newItem.ownership] = {};
      }

      if (item.personType) {
        if (
          !result[newItem.ownership][PersonType[item.personType].toLowerCase()]
        ) {
          result[newItem.ownership][PersonType[item.personType].toLowerCase()] =
            {};
        }

        result[newItem.ownership][PersonType[item.personType].toLowerCase()][
          newItem.periodType
        ] = {
          available: Number(
            settingsMap.has(limitTableValue?.value)
              ? settingsMap.get(limitTableValue?.value)
              : 0
          ),
          current: newItem.current,
          max: Number(
            settingsMap.has(limitTableValue?.max)
              ? settingsMap.get(limitTableValue?.max)
              : 0
          ),
          isUnderAnalysis: item.isUnderAnalysis > 0,
        };
      } else {
        result[newItem.ownership][newItem.periodType] = {
          available: Number(
            settingsMap.has(limitTableValue?.value)
              ? settingsMap.get(limitTableValue?.value)
              : 0
          ),
          current: newItem.current,
          max: Number(
            settingsMap.has(limitTableValue?.max)
              ? settingsMap.get(limitTableValue?.max)
              : 0
          ),
          isUnderAnalysis: item.isUnderAnalysis > 0,
        };
      }
    }
  }
  return result;
};

export const PixLimitByOwnershipMapper = (items) => {
  const { transactionLimitsIndirect, settings } = items;
  const settingsMap = new Map<string, number>();

  for (const s of settings) {
    settingsMap.set(s.key, s.value);
  }
  const result = {};

  if (transactionLimitsIndirect.length) {
    Object.assign(result, {
      nightlyTimeType: transactionLimitsIndirect[0].period,
    });
    for (const item of transactionLimitsIndirect) {
      const newItem = {
        ownership: OwnershipTypeMapper[item.ownershipType],
        periodType: PeriodType[item.periodType].toLowerCase(),
        current: item.limit,
      };
      const limitTableValue = item.personType
        ? SETTINGS_KEYS_OBJECT[OwnershipType[item.ownershipType]][
            PersonType[item.personType]
          ][PeriodType[item.periodType]]
        : SETTINGS_KEYS_OBJECT[OwnershipType[item.ownershipType]][
            PeriodType[item.periodType]
          ];

      if (item.personType) {
        result[newItem.periodType] = {
          available: Number(
            settingsMap.has(limitTableValue?.value)
              ? settingsMap.get(limitTableValue?.value)
              : 0
          ),
          current: newItem.current,
          max: Number(
            settingsMap.has(limitTableValue?.max)
              ? settingsMap.get(limitTableValue?.max)
              : 0
          ),
          isUnderAnalysis: item.isUnderAnalysis > 0,
        };
      } else {
        if (!result[newItem.periodType]) {
          result[newItem.periodType] = {};
        }
        result[newItem.periodType] = {
          available: Number(
            settingsMap.has(limitTableValue?.value)
              ? settingsMap.get(limitTableValue?.value)
              : 0
          ),
          current: newItem.current,
          max: Number(
            settingsMap.has(limitTableValue?.max)
              ? settingsMap.get(limitTableValue?.max)
              : 0
          ),
          isUnderAnalysis: item.isUnderAnalysis > 0,
        };
      }
    }
  }
  return result;
};
