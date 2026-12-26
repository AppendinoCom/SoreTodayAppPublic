import { expect, it } from 'vitest';
import { exerciseLinksOf, nameMatcher } from './exercise-links.js';

const entries = [
  { libraryId: '0047', name: 'barbell incline bench press' },
  { libraryId: '0031', name: 'barbell curl' },
  { libraryId: '2135', name: 'weighted front plank' },
];
const links = exerciseLinksOf({
  'Barbell Incline Press': '0047',
  'Cable Curl': { is: '0031', was: '2135' },
  'Weighted Plank': { is: null, was: '2135' },
  'Curl, Barbell': null,
  'Gone Press': '9999',
});

it.each([
  ['decided by hand, in any spelling', 'incline BB press', '0047'],
  ['decided otherwise before', 'cable curls', '0031'],
  ['of the same words', 'Front Plank (Weighted)', '2135'],
  ['taken for another one before', 'Weighted Plank', null],
  ['none is, though the words are the same', 'Barbell Curl', null],
  ['the library no longer has', 'Gone Press', null],
  ['nobody knows', 'My own thing', null],
])('a name %s', (_, name, id) => {
  expect(nameMatcher(entries, links)(name)).toBe(id);
});

it('without names decided by hand only the words count', () => {
  const match = nameMatcher(entries, exerciseLinksOf(null));
  expect([match('Barbell Curl'), match('Barbell Incline Press')]).toEqual(['0031', null]);
});
