export const EducationLevel = Object.freeze({
  PRIMARY: 'primary',
  SECONDARY: 'secondary',
  HIGHER_SECONDARY: 'higher_secondary',
  DIPLOMA: 'diploma',
  UNDERGRADUATE: 'undergraduate',
  POSTGRADUATE: 'postgraduate',
  DOCTORATE: 'doctorate',
  CERTIFICATION: 'certification',
  OTHER: 'other',
} as const);

export type EducationLevel = (typeof EducationLevel)[keyof typeof EducationLevel];
export default EducationLevel;
