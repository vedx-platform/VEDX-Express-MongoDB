export const Gender = Object.freeze({
  MALE: 'male',
  FEMALE: 'female',
  OTHER: 'other',
} as const);

export type Gender = (typeof Gender)[keyof typeof Gender];
export default Gender;
