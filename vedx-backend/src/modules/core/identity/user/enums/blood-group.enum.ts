export const BloodGroup = Object.freeze({
  A_POSITIVE: 'a_positive',
  A_NEGATIVE: 'a_negative',
  B_POSITIVE: 'b_positive',
  B_NEGATIVE: 'b_negative',
  AB_POSITIVE: 'ab_positive',
  AB_NEGATIVE: 'ab_negative',
  O_POSITIVE: 'o_positive',
  O_NEGATIVE: 'o_negative',
  OTHER: 'other',
} as const);

export type BloodGroup = (typeof BloodGroup)[keyof typeof BloodGroup];
export default BloodGroup;
