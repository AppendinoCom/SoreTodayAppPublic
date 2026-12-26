import { afterEach, describe, expect, it } from 'vitest';
import { setLanguage } from '../text/text';
import { problemText } from './problemText';

afterEach(() => setLanguage('en', {}));

describe('what the server says when something cannot be done', () => {
  it('is said in the language of the page, with what stands in it', () => {
    setLanguage('de', {
      'No such workout': 'Dieses Workout gibt es nicht',
      'At most {count} live API keys': 'Höchstens {count} aktive API-Schlüssel',
      'There is no exercise {id}': 'Es gibt keine Übung {id}',
    });
    expect(problemText('No such workout')).toBe('Dieses Workout gibt es nicht');
    expect(problemText('At most 10 live API keys')).toBe('Höchstens 10 aktive API-Schlüssel');
    expect(problemText('There is no exercise lib.0025')).toBe('Es gibt keine Übung lib.0025');
  });

  it('stays as it came where the page does not know it', () => {
    expect(problemText('Something new happened')).toBe('Something new happened');
  });
});
