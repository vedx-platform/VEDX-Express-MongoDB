export const Occupation = Object.freeze({
  STUDENT: 'student',
  TEACHER: 'teacher',
  GOVERNMENT_EMPLOYEE: 'government_employee',
  PRIVATE_EMPLOYEE: 'private_employee',
  BUSINESS: 'business',
  FARMER: 'farmer',
  LABOURER: 'labourer',
  SELF_EMPLOYED: 'self_employed',
  UNEMPLOYED: 'unemployed',
  RETIRED: 'retired',
} as const);

export type Occupation = (typeof Occupation)[keyof typeof Occupation];
export default Occupation;
