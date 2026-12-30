export const Relation = Object.freeze({
  FATHER: 'father',
  MOTHER: 'mother',
  BROTHER: 'brother',
  SISTER: 'sister',
  SPOUSE: 'spouse',
  GUARDIAN: 'guardian',
  FRIEND: 'friend',
  RELATIVE: 'relative',
  HUSBAND: 'husband',
  WIFE: 'wife',
} as const);

export type Relation = (typeof Relation)[keyof typeof Relation];
export default Relation;
