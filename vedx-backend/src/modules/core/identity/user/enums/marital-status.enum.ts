export const MaritalStatus = Object.freeze({
  SINGLE: 'single',
  MARRIED: 'married',
  DIVORCED: 'divorced',
  WIDOWED: 'widowed',
  SEPARATED: 'separated',
} as const);

export type MaritalStatus = (typeof MaritalStatus)[keyof typeof MaritalStatus];
export default MaritalStatus;
