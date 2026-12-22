export default {
  type: 'object',
  properties: {
    agency: { type: 'string' },
    bankAccountType: { type: 'string' },
    bankName: { type: 'string' },
    taxIdentifier: { type: 'string' },
    payment_source: { type: 'string' },
    name: { type: 'string' },
    pixKey: { type: 'string' },
    status: { type: 'string' },
  },
  required: ['taxIdentifier'],
} as const;
