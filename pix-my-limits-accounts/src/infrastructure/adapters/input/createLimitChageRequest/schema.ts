export default {
  type: 'object',
  properties: {
    periodType: { type: 'number' },
    limit: { type: 'number' },
    ownershipType: { type: 'number' },
    personType: { type: 'number' },
  },
  required: ['periodType', 'limit', 'ownershipType'],
} as const;
