export const ScoreType = Object.freeze({
  PERCENTAGE: 'percentage',
  CGPA: 'cgpa',
  GRADE: 'grade',
  NONE: 'none',
} as const);

export type ScoreType = (typeof ScoreType)[keyof typeof ScoreType];
export default ScoreType;
