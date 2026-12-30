export const Religion = Object.freeze({
  HINDU: 'hindu',
  MUSLIM: 'muslim',
  CHRISTIAN: 'christian',
  SIKH: 'sikh',
  BUDDHIST: 'buddhist',
  JAIN: 'jain',
  JEWISH: 'jewish',
  ATHEIST: 'atheist',
  OTHER: 'other',
} as const);

export type Religion = (typeof Religion)[keyof typeof Religion];
export default Religion;
