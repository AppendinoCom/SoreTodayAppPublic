import { readdirSync, readFileSync } from 'node:fs';
import { afterEach, describe, expect, it } from 'vitest';
import { planText, routineText, setPlanTexts } from './planTexts';

afterEach(() => setPlanTexts({}));

describe('the texts of the ready-made plans', () => {
  it('are shown in the language where they are still ours', () => {
    setPlanTexts({ 'Deload Week': 'Ľahší týždeň', 'Brace first.': 'Najprv spevni trup.' });
    expect(planText('Deload Week')).toBe('Ľahší týždeň');
    expect(planText('My own note.\n\nBrace first.')).toBe('My own note.\n\nNajprv spevni trup.');
    expect(planText('constructor')).toBe('constructor');
  });

  it('leave a routine the name its lifter may have given it', () => {
    setPlanTexts({ Push: 'Tlaky', 'Upper 1': 'Vrch 1', 'Full Body · 3 days': 'Celé telo · 3 dni' });
    expect(routineText('Push')).toBe('Push');
    expect(routineText('Upper 1')).toBe('Upper 1');
    expect(routineText('Full Body · 3 days')).toBe('Celé telo · 3 dni');
  });

  it('are the same texts in every language', () => {
    const folder = new URL('../../../app/assets/plan_texts/', import.meta.url);
    const keys = readdirSync(folder)
      .filter((file) => file.endsWith('.json'))
      .map((file) =>
        Object.keys(JSON.parse(readFileSync(new URL(file, folder), 'utf8')) as object),
      );
    for (const own of keys) expect(own).toEqual(keys[0]);
  });
});
