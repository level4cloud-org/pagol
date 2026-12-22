export default {
  type: 'object',
  properties: {
    agency: { type: 'string' },
    accountId: { type: 'string' },
    bankAccountType: { type: 'string' },
    bankName: { type: 'string' },
    taxIdentifier: { type: 'string' },
    payment_source: { type: 'string' },
    name: { type: 'string' },
    pixKey: { type: 'string' },
    status: { type: 'string' },
  },
  required: ['accountId'],
} as const;
