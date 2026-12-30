export const CasteCategory = Object.freeze({
  GENERAL: 'general',
  OBC: 'obc',
  SC: 'sc',
  ST: 'st',
  EWS: 'ews',
  OTHER: 'other',
} as const);

export type CasteCategory = (typeof CasteCategory)[keyof typeof CasteCategory];
export default CasteCategory;
