export const Allergy = Object.freeze({
  NONE: 'none',
  PEANUTS: 'peanuts',
  MILK: 'milk',
  EGGS: 'eggs',
  TREE_NUTS: 'tree_nuts',
  SOY: 'soy',
  WHEAT: 'wheat',
  FISH: 'fish',
  SHELLFISH: 'shellfish',
  LATEX: 'latex',
  POLLEN: 'pollen',
  DUST: 'dust',
  PETS: 'pets',
  MEDICINE: 'medicine',
  OTHER: 'other',
} as const);

export type Allergy = (typeof Allergy)[keyof typeof Allergy];
export default Allergy;
