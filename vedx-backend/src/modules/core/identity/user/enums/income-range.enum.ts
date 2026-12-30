export const IncomeRange = Object.freeze({
  BELOW_1_LAKH: 'below_1_lakh',
  BETWEEN_1_3_LAKH: 'between_1_3_lakh',
  BETWEEN_3_5_LAKH: 'between_3_5_lakh',
  BETWEEN_5_10_LAKH: 'between_5_10_lakh',
  BETWEEN_10_20_LAKH: 'between_10_20_lakh',
  BETWEEN_20_30_LAKH: 'between_20_30_lakh',
  BETWEEN_30_40_LAKH: 'between_30_40_lakh',
  BETWEEN_40_50_LAKH: 'between_40_50_lakh',
  BETWEEN_50_60_LAKH: 'between_50_60_lakh',
  BETWEEN_60_70_LAKH: 'between_60_70_lakh',
  BETWEEN_70_80_LAKH: 'between_70_80_lakh',
  BETWEEN_80_90_LAKH: 'between_80_90_lakh',
  BETWEEN_90_1_CR: 'between_90_1_cr',
  ABOVE_1_CR: 'above_1_cr',
} as const);

export type IncomeRange = (typeof IncomeRange)[keyof typeof IncomeRange];
export default IncomeRange;
