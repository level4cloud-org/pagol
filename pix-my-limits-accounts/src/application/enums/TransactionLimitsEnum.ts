export enum NightlyTimeType {
  TWENTY = 1,
  TWENTY_TWO = 2,
}

export enum OwnershipType {
  SAME_OWNERSHIP = 1,
  OTHER_OWNERSHIP = 2,
  WITHDRAW_CHANGE = 3,
  SAFE_CONTACTS = 4,
}

export enum OwnershipTypeMapper {
  sameOwnership = 1,
  otherOwnership = 2,
  withdrawChange = 3,
  safeContacts = 4,
}

// export enum OwnershipTypeMapper {
//   SAME_OWNERSHIP = 'sameOwnership',
//   OTHER_OWNERSHIP = 'otherOwnership',
//   WITHDRAW_CHANGE = 'withdrawChange',
//   SAFE_CONTACTS = 'safeContacts',
// }

export const OwnershipMap = new Map<OwnershipType, string>([
  [OwnershipType.SAME_OWNERSHIP, 'sameOwnership'],
  [OwnershipType.OTHER_OWNERSHIP, 'otherOwnership'],
  [OwnershipType.WITHDRAW_CHANGE, 'withdrawChange'],
  [OwnershipType.SAFE_CONTACTS, 'safeContacts'],
]);

export enum PeriodType {
  DAILY = 1,
  NIGHTLY = 2,
}

export const PeriodTypeMap = new Map<PeriodType, keyof typeof PeriodType>([
  [PeriodType.DAILY, 'DAILY'],
  [PeriodType.NIGHTLY, 'NIGHTLY'],
]);

export enum PersonType {
  PERSON = 1,
  LEGAL = 2,
}

export const PersonTypeMap = new Map<PersonType, keyof typeof PersonType>([
  [PersonType.PERSON, 'PERSON'],
  [PersonType.LEGAL, 'LEGAL'],
]);

export enum NewBankAccountType {
  CURRENT = 'CURRENT',
  SAVINGS = 'SAVINGS',
  PAYMENTS = 'PAYMENTS',
}
