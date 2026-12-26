import { Plus, X } from 'lucide-react';
import { useEffortShown } from '../../prefs/EffortShown';
import { CheckLabel } from '../../ui/CheckLabel';
import { Menu } from '../../ui/Menu';
import { setTypeName } from '../cells';
import { INTENSITY_TYPES, type Loose, type PlannedSet, type SlotDocument } from '../model';
import { useSlotLoad } from '../PercentLoads';
import { newIntensitySet, setTypeOf, slotSets, withSets } from '../sets';
import { patchSetAt, removeSetAt, type SlotChange } from '../slotPatches';
import { FieldCell } from './FieldCell';
import { intensityFields, type SetField } from './setFields';
import { asStart, t } from '../../text/text';

type OnChange = (change: SlotChange, what: string) => void;

/** The figures keep to their width; what is said in words takes the rest of the line. */
const WIDTH: Partial<Record<SetField['key'], string>> = {
  reps: 'min-w-12 flex-1',
  holdSeconds: 'min-w-12 flex-1',
  percent: 'w-16',
  rir: 'w-11',
  rest: 'w-[52px]',
};

/** One set after the last one: its name, then a field for each thing its kind has. */
function IntensityRow({
  slot,
  set,
  number,
  onPatch,
  onRemove,
}: {
  slot: SlotDocument;
  set: PlannedSet;
  number: number;
  onPatch: (patch: Loose) => void;
  onRemove: () => void;
}) {
  const effort = useEffortShown();
  const { weightOf } = useSlotLoad(slot);
  const name = setTypeName(setTypeOf(set));
  const about = t('{type} set {number}', { type: name, number });
  const fields = intensityFields(set, effort, weightOf);
  return (
    <li className="border-b border-line pb-2.5 pt-1.5 last:border-b-0">
      <div className="flex items-center justify-between text-[13px]">
        {asStart(name)}
        <button
          type="button"
          className="btn btn-ghost p-1"
          aria-label={t('Remove {set}', { set: about })}
          title={t('Remove {set}', { set: about })}
          onClick={onRemove}
        >
          <X size={13} />
        </button>
      </div>
      <div className="flex flex-wrap gap-x-1.5 gap-y-1">
        {fields.map((field) => (
          <div key={field.key} className={WIDTH[field.key] ?? 'min-w-20 flex-[2]'}>
            <span className="block truncate text-xs text-mu" aria-hidden>
              {field.label}
            </span>
            <FieldCell
              set={set}
              field={{ ...field, placeholder: field.placeholder ?? '' }}
              about={about}
              onPatch={onPatch}
            />
          </div>
        ))}
      </div>
      {setTypeOf(set) === 'myoRep' && (
        <CheckLabel
          className="mt-1"
          checked={set.allowExtraSets === true}
          onChange={(isOn) => onPatch({ allowExtraSets: isOn || null })}
        >
          {t('Extra sets allowed')}
        </CheckLabel>
      )}
    </li>
  );
}

/** The sets after the working ones: drops, partials, holds, myo-reps. */
export function IntensityRows({ slot, onChange }: { slot: SlotDocument; onChange: OnChange }) {
  const sets = slotSets(slot).intensity;
  const add = (type: string) =>
    onChange(
      (entry) => {
        const now = slotSets(entry).intensity;
        const like = now.findLast((set) => setTypeOf(set) === type) ?? newIntensitySet(type);
        return withSets(entry, { intensity: [...now, { ...like }] });
      },
      t('add a {type} set', { type: setTypeName(type) }),
    );
  return (
    <>
      <h3 className="desk-label">
        {t('After the last set')}
        <Menu
          label={t('Add a set after the last one')}
          className="btn btn-ghost btn-sm ml-auto px-1.5 py-0.5"
          items={INTENSITY_TYPES.map((type) => ({
            label: asStart(setTypeName(type)),
            onSelect: () => add(type),
          }))}
        >
          <Plus size={13} /> {t('Add set')}
        </Menu>
      </h3>
      <ul>
        {sets.map((set, index) => {
          const about = t('{type} set {number}', {
            type: setTypeName(setTypeOf(set)),
            number: index + 1,
          });
          return (
            <IntensityRow
              key={index}
              {...{ slot, set }}
              number={index + 1}
              onPatch={(patch) =>
                onChange(patchSetAt('intensity', index, patch), t('change a {set}', { set: about }))
              }
              onRemove={() =>
                onChange(removeSetAt('intensity', index), t('remove a {set}', { set: about }))
              }
            />
          );
        })}
      </ul>
    </>
  );
}
