import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/movement-families.json' with { type: 'json' };
import { movementOf } from './movement.js';

/** The names the app is held to as well (`app/test/domain/library/movement_test.dart`). */

const familyOf = (name: string): string =>
  movementOf({
    ...{ id: name, name, source: 'library', input_mode: null },
    ...{ primary_muscles: [], equipment: [] },
  });

describe('the name alone says the movement', () => {
  it.each(Object.entries(shared.families))('%s', (family, names) => {
    expect(Object.fromEntries(names.map((name) => [name, familyOf(name)]))).toEqual(
      Object.fromEntries(names.map((name) => [name, family])),
    );
  });
});
