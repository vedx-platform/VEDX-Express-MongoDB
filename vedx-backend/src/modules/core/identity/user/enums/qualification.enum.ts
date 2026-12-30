export const Qualification = Object.freeze({
  NONE: 'none',
  PRIMARY: 'primary',
  SECONDARY: 'secondary',
  HIGH_SCHOOL: 'high_school',
  DIPLOMA: 'diploma',
  GRADUATE: 'graduate',
  POST_GRADUATE: 'post_graduate',
  DOCTORATE: 'doctorate',
} as const);

export type Qualification = (typeof Qualification)[keyof typeof Qualification];
export default Qualification;
