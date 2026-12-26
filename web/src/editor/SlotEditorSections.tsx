import { Plus, Sparkles } from 'lucide-react';
import { FieldWrap } from '../ui/Fields';
import { setTypeName } from './cells';
import { listOf, withList } from './choices';
import { ChoiceListEditor } from './ChoiceListEditor';
import { INTENSITY_TYPES, INPUT_MODES, type PlannedSet, type SlotDocument } from './model';
import { effortName } from '../prefs/effort';
import { useEffortShown } from '../prefs/EffortShown';
import { slotRules, type Whole } from './rules';
import { SlotRule } from './RuleField';
import { IntensityCard } from './IntensityCard';
import { EffortOptions, WarmupRow, WorkingRow } from './SlotSetEditors';
import {
  addIntensitySet,
  addWorkingSet,
  removeIntensitySet,
  removeWorkingSet,
  setRestOfAll,
  setRirOfAll,
  setWarmupCount,
  slotSets,
  updateIntensitySet,
  updateText,
  updateWorkingSet,
  withInputMode,
  withSets,
} from './sets';
import { t } from '../text/text';

interface SectionProps {
  slot: SlotDocument;
  onChange: (slot: SlotDocument) => void;
}

export function SlotModeFields({ slot, whole, onChange }: SectionProps & { whole: Whole }) {
  const mode = slot.input ?? 'numeric';
  return (
    <>
      <div className="grid grid-cols-2 gap-3">
        <FieldWrap label={t('How sets are logged')}>
          <select
            className="field"
            value={mode}
            onChange={(event) => onChange(withInputMode(slot, event.target.value))}
          >
            {INPUT_MODES.map((value) => (
              <option key={value} value={value}>
                {value === 'numeric'
                  ? t('Weight × reps')
                  : value === 'time'
                    ? t('Time')
                    : value === 'text'
                      ? t('Text')
                      : value === 'distance'
                        ? t('Distance')
                        : t('Choice list')}
              </option>
            ))}
          </select>
        </FieldWrap>
        {slotRules(slot, whole).length > 0 && (
          <div>
            <span className="label">{t('Progression rule')}</span>
            <SlotRule slot={slot} whole={whole} onChange={(change) => onChange(change(slot))} />
          </div>
        )}
      </div>
      {mode === 'choice' && (
        <ChoiceListEditor
          list={listOf(slot.choices)}
          field="field"
          onChange={(list) => onChange(withList(slot, list))}
        />
      )}
    </>
  );
}

interface SetSectionProps extends SectionProps {
  /** The sets have a field for the percentage of the maximum. */
  inPercent: boolean;
}

export function WarmupSection({ slot, inPercent, onChange }: SetSectionProps) {
  const warmups = slotSets(slot).warmups;
  const update = (index: number, set: PlannedSet) => {
    const next = [...warmups];
    next[index] = set;
    onChange(withSets(slot, { warmups: next }));
  };
  return (
    <section>
      <div className="mb-2 flex items-center justify-between">
        <h3 className="text-sm font-semibold">{t('Warm-ups')}</h3>
        <div className="flex items-center gap-1">
          <button
            type="button"
            className="btn btn-secondary btn-icon"
            aria-label={t('Fewer warm-ups')}
            disabled={warmups.length === 0}
            onClick={() => onChange(setWarmupCount(slot, warmups.length - 1))}
          >
            −
          </button>
          <span className="w-6 text-center font-mono text-sm">{warmups.length}</span>
          <button
            type="button"
            className="btn btn-secondary btn-icon"
            aria-label={t('More warm-ups')}
            disabled={warmups.length >= 8}
            onClick={() => onChange(setWarmupCount(slot, warmups.length + 1))}
          >
            <Plus size={14} />
          </button>
        </div>
      </div>
      {warmups.length > 0 && (
        <div className="space-y-2">
          {warmups.map((set, index) => (
            <WarmupRow
              key={index}
              {...{ slot, set, inPercent }}
              onChange={(next) => update(index, next)}
            />
          ))}
        </div>
      )}
    </section>
  );
}

function EffortOfAll({ slot, onChange }: SectionProps) {
  const effort = useEffortShown();
  if (effort === null) return null;
  return (
    <select
      className="field w-auto py-1 text-xs"
      aria-label={t('Set {scale} on all working sets', { scale: effortName(effort) })}
      value=""
      onChange={(event) =>
        event.target.value !== '' &&
        onChange(
          setRirOfAll(slot, event.target.value === 'none' ? null : Number(event.target.value)),
        )
      }
    >
      <option value="">{effortName(effort)}</option>
      <option value="none">{t('none')}</option>
      <EffortOptions scale={effort} />
    </select>
  );
}

function BulkControls({ slot, onChange }: SectionProps) {
  return (
    <div className="flex items-center gap-1 text-xs text-mu">
      <span>{t('All:')}</span>
      <EffortOfAll slot={slot} onChange={onChange} />
      <select
        className="field w-auto py-1 text-xs"
        aria-label={t('Set rest on all working sets')}
        value=""
        onChange={(event) =>
          event.target.value !== '' &&
          onChange(
            setRestOfAll(slot, event.target.value === 'none' ? null : Number(event.target.value)),
          )
        }
      >
        <option value="">{t('rest')}</option>
        <option value="none">{t('none')}</option>
        {[30, 45, 60, 90, 120, 150, 180, 240, 300].map((value) => (
          <option key={value} value={value}>
            {t('{seconds}s', { seconds: value })}
          </option>
        ))}
      </select>
    </div>
  );
}

export function WorkingSetsSection({ slot, inPercent, onChange }: SetSectionProps) {
  const working = slotSets(slot).working;
  return (
    <section>
      <div className="mb-2 flex items-center justify-between">
        <h3 className="text-sm font-semibold">{t('Working sets')}</h3>
        {working.length > 1 && <BulkControls slot={slot} onChange={onChange} />}
      </div>
      <div className="space-y-2">
        {working.map((set, index) => (
          <WorkingRow
            key={index}
            {...{ slot, index, set, inPercent }}
            canRemove={working.length > 1}
            onChange={(next) => onChange(updateWorkingSet(slot, index, next))}
            onRemove={() => onChange(removeWorkingSet(slot, index))}
          />
        ))}
      </div>
      <button
        type="button"
        className="btn btn-secondary btn-sm mt-2"
        onClick={() => onChange(addWorkingSet(slot))}
      >
        <Plus size={14} /> {t('Add set')}
      </button>
    </section>
  );
}

export function IntensitySection({ slot, onChange }: SectionProps) {
  const intensity = slotSets(slot).intensity;
  return (
    <section>
      <div className="mb-2 flex items-center justify-between">
        <h3 className="flex items-center gap-1.5 text-sm font-semibold">
          <Sparkles size={14} className="text-pu" /> {t('Intensity sets')}
        </h3>
        <select
          className="field w-auto py-1 text-xs"
          aria-label={t('Add intensity set')}
          value=""
          onChange={(event) =>
            event.target.value && onChange(addIntensitySet(slot, event.target.value))
          }
        >
          <option value="">{t('Add…')}</option>
          {INTENSITY_TYPES.map((type) => (
            <option key={type} value={type}>
              {setTypeName(type)}
            </option>
          ))}
        </select>
      </div>
      {intensity.length === 0 ? (
        <p className="text-xs text-mu">{t('Drop sets, partials, holds after the working sets.')}</p>
      ) : (
        <div className="space-y-2">
          {intensity.map((set, index) => (
            <IntensityCard
              key={index}
              {...{ slot, set }}
              onChange={(next) => onChange(updateIntensitySet(slot, index, next))}
              onRemove={() => onChange(removeIntensitySet(slot, index))}
            />
          ))}
        </div>
      )}
    </section>
  );
}

export function SlotNotesFields({ slot, onChange }: SectionProps) {
  return (
    <div className="grid gap-3">
      <FieldWrap
        label={t('Note for this exercise')}
        hint={t("Overrides the exercise's own note when set")}
      >
        <textarea
          className="field"
          rows={2}
          value={slot.note ?? ''}
          onChange={(event) => onChange(updateText(slot, 'note', event.target.value))}
        />
      </FieldWrap>
      {slot.input !== 'distance' && (
        <FieldWrap label={t('Rest note')}>
          <input
            className="field"
            placeholder={t('2-3 min')}
            value={slot.restNote ?? ''}
            onChange={(event) => onChange(updateText(slot, 'restNote', event.target.value))}
          />
        </FieldWrap>
      )}
    </div>
  );
}
