import { describe, expect, it } from 'vitest';
import { equipmentCloseness, fitsWish, isEquipmentId, rankByWish } from './exercise-finder.js';

const exercise = (name: string, muscle: string, ...equipment: string[]) => ({
  id: name,
  name,
  primary_muscles: [muscle],
  equipment,
  input_mode: null,
  source: 'library',
});

const legPress = exercise('Sled 45° Leg Press', 'Quads', 'sled-machine');
const calfRaise = exercise('Machine Standing Calf Raise', 'Calves', 'machine');
const deadlift = exercise('Machine Deadlift', 'Glutes', 'machine');
const row = exercise('Cable Seated Row', 'Mid Back', 'cable');
const pulldown = exercise('Cable Pulldown', 'Lats', 'cable');
const all = [calfRaise, deadlift, legPress, row, pulldown];

const found = (wish: Parameters<typeof rankByWish>[1]) => rankByWish(all, wish).map((e) => e.name);

describe('finding an exercise by its equipment', () => {
  it('puts what is made for the machine before what can be done on it too', () => {
    expect(found({ equipment: 'leg-press' })).toEqual([legPress.name, calfRaise.name]);
    expect(equipmentCloseness(legPress, 'leg-press')).toBe(1);
    expect(equipmentCloseness(calfRaise, 'leg-press')).toBe(2);
  });

  it('takes the words exercises list', () => {
    expect(found({ equipment: 'machine' })).toEqual([calfRaise.name, deadlift.name]);
    expect(found({ equipment: 'cable' })).toEqual([pulldown.name, row.name]);
  });

  it('does not offer an exercise on an unnamed machine for one the library has nothing for', () => {
    expect(found({ equipment: 'hip-thrust-machine' })).toEqual([]);
  });

  it('knows the items of a gym and the words of exercises, and nothing else', () => {
    for (const id of ['leg-press', 'machine', 'bodyweight', 'other', 'sled-machine'])
      expect(isEquipmentId(id), id).toBe(true);
    for (const id of ['Leg press', 'booty-builder', 'constructor', ''])
      expect(isEquipmentId(id), id).toBe(false);
  });
});

describe('finding an exercise by its muscle', () => {
  it('takes a whole region for every muscle of it', () => {
    expect(found({ muscle: 'Back' })).toEqual([pulldown.name, row.name]);
    expect(found({ muscle: 'Lats' })).toEqual([pulldown.name]);
  });

  it('asks for the muscle and the equipment together, and for nothing when neither is given', () => {
    expect(found({ muscle: 'Calves', equipment: 'leg-press' })).toEqual([calfRaise.name]);
    expect(fitsWish(row, {})).toBe(true);
  });
});
