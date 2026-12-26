import { renderToStaticMarkup } from 'react-dom/server';
import type { ReactNode } from 'react';
import { describe, expect, it, vi } from 'vitest';
import type { PlanLoad } from '../../api/types';
import type { SlotDocument } from '../model';
import { PercentLoadsFor } from '../PercentLoads';
import { WorkingRow } from '../SlotSetEditors';
import { PercentMaxField } from './PercentFields';
import { PrescriptionCells, PrescriptionHeads } from './PrescriptionCells';
import { WarmupRows, WorkingRows } from './SetRows';

const shown = vi.hoisted(() => ({ effort: 'rir' as 'rir' | null }));
vi.mock('../../prefs/EffortShown', () => ({ useEffortShown: () => shown.effort }));
vi.mock('../../prefs/PreferencesProvider', () => ({
  usePreferences: () => ({ prefs: { weightUnit: 'kg' } }),
}));
vi.mock('../../catalog/useExerciseCatalog', () => ({
  useExerciseCatalog: () => ({
    nameOf: (id: string) => ({ squat: 'Back Squat', paused: 'Paused Squat' })[id] ?? id,
  }),
}));

const nothing = () => undefined;
const slot: SlotDocument = {
  id: 's',
  exercise: 'paused',
  percentOf: 'squat',
  warmups: [
    { reps: '5', percent: '50' },
    { reps: '3', intensity: 'light' },
  ],
  sets: [
    { reps: '5', percent: '75', rir: 2 },
    { reps: '5', percent: '80-85', rir: 2 },
  ],
};
const plain: SlotDocument = { id: 'p', exercise: 'squat', sets: [{ x: 3, reps: '8' }] };
const loads: PlanLoad[] = [
  {
    exercise_id: 'paused',
    max_of: 'squat',
    one_rep_max_kg: 120,
    loads: [
      { percent: '50', from_kg: 60, to_kg: 60 },
      { percent: '75', from_kg: 90, to_kg: 90 },
      { percent: '80-85', from_kg: 95, to_kg: 100 },
    ],
  },
];
const markup = (node: ReactNode) =>
  renderToStaticMarkup(<PercentLoadsFor loads={loads}>{node}</PercentLoadsFor>);
const labels = (html: string) =>
  [...html.matchAll(/aria-label="([^"]*)"/g)].map(([, name]) => name);
const textOf = (html: string) => html.replace(/<[^>]+>/g, '\n').replace(/\n+/g, '\n');

const cells = (of: SlotDocument, inPercent: boolean) =>
  markup(
    <PrescriptionCells
      {...{ slot: of, inPercent }}
      row={0}
      about="it"
      techniques={[]}
      onChange={nothing}
    />,
  );

describe('percentages in the day table', () => {
  it('take a column only where some are planned', () => {
    expect(textOf(markup(<PrescriptionHeads inPercent={false} />))).not.toContain('1RM');
    expect(textOf(markup(<PrescriptionHeads inPercent />))).toContain('% of 1RM');
    expect(labels(cells(plain, false))).toEqual([
      ...['Warm-up sets of it', 'Working sets of it', 'RIR of it', 'Rest of it'],
    ]);
  });

  it('are typed where they stand, with their weight under them', () => {
    const html = cells(slot, true);
    expect(html).toContain('value="75, 80–85"');
    expect(textOf(html)).toContain('90–100 kg');
  });

  it('are not for an exercise done by time', () => {
    expect(cells({ ...plain, input: 'time' }, true)).toMatch(/readOnly=""[^>]*% of 1RM of it/i);
  });
});

describe('percentages in the details of an exercise', () => {
  const working = (of: SlotDocument, inPercent: boolean) =>
    markup(<WorkingRows {...{ slot: of, inPercent }} startsHere={false} onChange={nothing} />);

  it('are a field of each set, with what it weighs', () => {
    expect(labels(working(plain, false))).not.toContain('% of 1RM of set 1');
    const html = working(slot, true);
    expect(labels(html)).toContain('% of 1RM of set 2');
    expect(html).toContain('value="80–85"');
    expect(textOf(html)).toContain('90 kg');
    expect(textOf(html)).toContain('95–100 kg');
    shown.effort = null;
    expect(labels(working(slot, true))).not.toContain('RIR of set 1');
    shown.effort = 'rir';
  });

  it('stand in place of the word a warm-up has not been given', () => {
    const names = labels(markup(<WarmupRows slot={slot} inPercent onChange={nothing} />));
    expect(names).toContain('% of 1RM of warm-up set 1');
    expect(names).toContain('Load of warm-up set 2');
    expect(names).not.toContain('% of 1RM of warm-up set 2');
  });

  it('leave the empty bar of a first warm-up in words', () => {
    const bar: SlotDocument = { ...slot, warmups: [{ reps: '15', intensity: 'empty bar' }] };
    expect(markup(<WarmupRows slot={bar} inPercent onChange={nothing} />)).toContain(
      '<option value="empty bar" selected="">Empty bar</option>',
    );
  });

  it('say whose maximum they are of', () => {
    const html = markup(<PercentMaxField slot={slot} onChange={nothing} onPickMax={nothing} />);
    expect(textOf(html)).toContain('Paused Squat\nBack Squat\nAnother exercise…');
    expect(html).toContain('<option value="squat" selected="">');
    expect(textOf(html)).toContain('≈ 120 kg from the last 4 months');
  });

  it('are a field of each set on the phone too', () => {
    const row = (inPercent: boolean) =>
      markup(
        <WorkingRow
          {...{ slot, inPercent }}
          index={0}
          set={slot.sets![0]!}
          canRemove
          onChange={nothing}
          onRemove={nothing}
        />,
      );
    expect(labels(row(false))).not.toContain('% of 1RM');
    expect(labels(row(true))).toContain('% of 1RM');
    expect(textOf(row(true))).toContain('90 kg');
  });
});
