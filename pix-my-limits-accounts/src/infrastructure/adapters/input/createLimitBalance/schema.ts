export default {
  type: 'object',
  properties: {
    accountId: { type: 'string' },
    value: { type: 'number' },
    ownershipType: { type: 'number' },
    personType: { type: 'number' },
  },
  required: ['accountId', 'value', 'ownershipType'],
} as const;
