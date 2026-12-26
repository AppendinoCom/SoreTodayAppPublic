import { expect, it } from 'vitest';
import { missingEquipment } from './equipment-needs.js';

it('needs the pec deck for a pec deck exercise, not any machine', () => {
  const legs = new Set(['leg-press']);
  for (const name of ['Reverse Pec Deck', 'Pec Deck (w/ Integrated)']) {
    expect(missingEquipment({ name, equipment: ['machine'] }, legs)).toEqual(['pec-deck']);
  }
});
