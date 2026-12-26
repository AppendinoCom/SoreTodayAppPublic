import { isValidElement, type ReactElement, type ReactNode } from 'react';
import { describe, expect, it, vi } from 'vitest';
import type { RoutineDocument } from './model';
import { newSlot } from './sets';
import type { DayEdit } from './routine';
import { SlotRows } from './SlotList';

type AnyProps = Record<string, unknown> & { children?: ReactNode };

// The rows are called as functions here, where a context cannot be read.
vi.mock('../prefs/EffortShown', () => ({ useEffortShown: () => 'rir' }));
vi.mock('./PercentLoads', () => ({ usePercentWords: () => () => null }));
vi.mock('../ui/Menu', () => ({
  Menu: ({ items }: { items: readonly { label: string; onSelect: () => void }[] }) =>
    items.map(({ label, onSelect }) => (
      <button key={label} aria-label={label} onClick={onSelect} />
    )),
}));

/** The elements a tree of components without hooks draws, buttons included. */
function drawn(node: ReactNode): ReactElement<AnyProps>[] {
  if (Array.isArray(node)) return node.flatMap(drawn);
  if (!isValidElement<AnyProps>(node)) return [];
  if (typeof node.type === 'function')
    return drawn((node.type as (props: AnyProps) => ReactNode)(node.props));
  return [node, ...drawn(node.props.children)];
}

const routine: RoutineDocument = {
  id: 'r1',
  name: 'Pull',
  slots: [newSlot('a', 'lib.1'), newSlot('b', 'lib.2'), newSlot('c', 'lib.3')],
};

/** Presses the first button called `label` and gives back the routine it made. */
function press(label: string, from: RoutineDocument = routine): RoutineDocument {
  const onChange = vi.fn<DayEdit>();
  const tree = SlotRows({
    routine: from,
    onChange,
    onEditSlot: () => undefined,
    onReplaceSlot: () => undefined,
    onAddToSuperset: () => undefined,
    onRounds: () => undefined,
    exerciseName: (id) => id,
  });
  const button = drawn(tree).find((element) => element.props['aria-label'] === label);
  (button!.props['onClick'] as () => void)();
  return onChange.mock.calls[0]![0](from);
}

const ids = (value: RoutineDocument) => (value.slots ?? []).map((slot) => slot.id);

describe('the actions of a row', () => {
  it('move, remove and group the exercise they stand on', () => {
    expect(ids(press('Move down'))).toEqual(['b', 'a', 'c']);
    expect(ids(press('Remove'))).toEqual(['b', 'c']);
    const grouped = press('Superset with lib.2');
    expect((grouped.slots ?? []).map((slot) => slot.superset)).toEqual(['A', 'A', undefined]);
    const alone = press('Take out of the superset', grouped);
    expect((alone.slots ?? []).map((slot) => slot.superset)).toEqual([
      undefined,
      undefined,
      undefined,
    ]);
  });
});
