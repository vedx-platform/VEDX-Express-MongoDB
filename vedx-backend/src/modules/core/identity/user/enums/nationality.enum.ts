export const Nationality = Object.freeze({
  INDIAN: 'indian',
} as const);

export type Nationality = (typeof Nationality)[keyof typeof Nationality];
export default Nationality;
