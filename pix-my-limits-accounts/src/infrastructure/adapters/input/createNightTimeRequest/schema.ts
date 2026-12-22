export default {
  type: 'object',
  properties: {
    period: { type: 'number' },
  },
  required: ['period'],
} as const;
