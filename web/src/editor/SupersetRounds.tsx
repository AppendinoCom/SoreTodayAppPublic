import { Plus, X } from 'lucide-react';
import { useState } from 'react';
import { effortName } from '../prefs/effort';
import { useEffortShown } from '../prefs/EffortShown';
import { CountStepper } from '../ui/CountStepper';
import { Drawer } from '../ui/Overlay';
import type { PlannedSet, RoutineDocument, SlotDocument } from './model';
import { usesPercent } from './percent';
import { PercentInput } from './PercentInput';
import { slotSets, setWarmupCount, updateWorkingSet, withReps, withRir } from './sets';
import { EffortOptions, NumberInput } from './SlotSetEditors';
import { changeSlot } from './slotPatches';
import type { DayEdit } from './routine';
import {
  MOST_ROUNDS,
  MOST_WARMUPS,
  removeRound,
  roundCount,
  roundRest,
  setRoundCount,
  setRoundRest,
  supersetOf,
} from './supersets';
import { t } from '../text/text';

/** What a target may say, by how the exercise is logged. */
const TARGET_HINT: Record<string, string> = {
  time: t('Time, e.g. 30 s'),
  text: t('Target'),
  distance: t('Time, e.g. 20 min'),
};

interface RoundsProps {
  members: SlotDocument[];
  nameOf: (slot: SlotDocument) => string;
  /** The exercises that had a percentage when the rounds were opened. */
  byPercent: ReadonlySet<string>;
  onChange: DayEdit;
}

/** The effort of a set, where the lifter tracks it. */
function RoundEffort({
  set,
  about,
  onChange,
}: {
  set: PlannedSet;
  about: string;
  onChange: (next: PlannedSet) => void;
}) {
  const effort = useEffortShown();
  if (!effort) return null;
  return (
    <select
      className="field w-24 shrink-0"
      aria-label={t('Target {scale} of {about}', {
        scale: effortName(effort),
        about,
      })}
      value={set.rir ?? ''}
      onChange={(event) =>
        onChange(withRir(set, event.target.value === '' ? null : Number(event.target.value)))
      }
    >
      <option value="">{effortName(effort)}</option>
      <EffortOptions scale={effort} />
    </select>
  );
}

/** The set of one exercise in a round: its target and its effort. The rest is the round's. */
function RoundSet({
  slot,
  index,
  set,
  name,
  inPercent,
  onChange,
}: {
  slot: SlotDocument;
  index: number;
  set: PlannedSet;
  name: string;
  inPercent: boolean;
  onChange: DayEdit;
}) {
  const about = t('{name}, round {round}', { name, round: index + 1 });
  const onSet = (next: PlannedSet) =>
    onChange(
      changeSlot(slot.id, (entry) => updateWorkingSet(entry, index, next)),
      t('change round {round} of {name}', { round: index + 1, name }),
      `round-${slot.id}-${index}`,
    );
  return (
    <div className="mb-2.5">
      <span className="mb-1 block truncate text-xs text-mu">{name}</span>
      <div className="flex items-start gap-2">
        <input
          className="field min-w-0 flex-1"
          aria-label={t('Target of {about}', { about })}
          placeholder={TARGET_HINT[slot.input ?? ''] ?? t('Reps, e.g. 8-12')}
          value={set.reps ?? ''}
          onChange={(event) => onSet(withReps(set, event.target.value))}
        />
        {inPercent && (
          <span className="w-24 shrink-0">
            <PercentInput
              {...{ slot, set }}
              label={t('% of 1RM of {about}', { about })}
              onChange={onSet}
            />
          </span>
        )}
        <RoundEffort {...{ set, about }} onChange={onSet} />
      </div>
    </div>
  );
}

function Round({ members, nameOf, byPercent, onChange, index }: RoundsProps & { index: number }) {
  const canRemove = roundCount(members) > 1;
  const first = members[0]!;
  return (
    <section className="border-t border-divider pt-2.5">
      <div className="mb-1 flex items-center justify-between">
        <h3 className="text-card-title-sm">{t('Round {round}', { round: index + 1 })}</h3>
        {canRemove && (
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            aria-label={t('Remove round {round}', { round: index + 1 })}
            title={t('Remove round')}
            onClick={() =>
              onChange(
                removeRound(first.id, index),
                t('remove round {round}', { round: index + 1 }),
              )
            }
          >
            <X size={15} />
          </button>
        )}
      </div>
      {members.map((slot) => {
        const set = slotSets(slot).working[index];
        if (!set) return null;
        const inPercent = byPercent.has(slot.id);
        return (
          <RoundSet
            key={slot.id}
            {...{ slot, index, set, inPercent, onChange }}
            name={nameOf(slot)}
          />
        );
      })}
    </section>
  );
}

/** What holds for the whole superset: its rounds, the rest after each, and warm-ups before them. */
function WholeSuperset({ members, nameOf, onChange }: Omit<RoundsProps, 'byPercent'>) {
  const first = members[0]!;
  const line = 'flex items-center justify-between gap-3 py-1 text-sm';
  return (
    <div className="mb-4">
      <div className={line}>
        {t('Rounds')}
        <CountStepper
          mark=""
          value={roundCount(members)}
          max={MOST_ROUNDS}
          label={t('Rounds')}
          onChange={(rounds) => onChange(setRoundCount(first.id, rounds), t('change the rounds'))}
        />
      </div>
      <div className={line}>
        {t('Rest after each round (s)')}
        <NumberInput
          ariaLabel={t('Rest after each round in seconds')}
          className="w-24"
          min={0}
          placeholder={t('None')}
          value={roundRest(members)}
          onChange={(rest) =>
            onChange(
              setRoundRest(first.id, rest),
              t('change the rest of the superset'),
              `round-rest-${first.id}`,
            )
          }
        />
      </div>
      <h3 className="mb-1 mt-4 text-card-title-sm">{t('Warm-up sets')}</h3>
      {members.map((slot) => (
        <div key={slot.id} className={line}>
          <span className="min-w-0 truncate">{nameOf(slot)}</span>
          <CountStepper
            mark=""
            min={0}
            value={slotSets(slot).warmups.length}
            max={MOST_WARMUPS}
            label={t('Warm-up sets of {name}', { name: nameOf(slot) })}
            onChange={(count) =>
              onChange(
                changeSlot(slot.id, (entry) => setWarmupCount(entry, count)),
                t('change the warm-ups of {name}', { name: nameOf(slot) }),
              )
            }
          />
        </div>
      ))}
    </div>
  );
}

/** The sets of a superset round by round, for the computer and the phone. */
export function SupersetRounds({
  day,
  slotId,
  nameOf,
  onChange,
  onClose,
}: {
  day: RoutineDocument;
  /** Any exercise of the superset. */
  slotId: string;
  nameOf: (slot: SlotDocument) => string;
  onChange: DayEdit;
  onClose: () => void;
}) {
  const members = supersetOf(day, slotId);
  // Kept while open: a percentage that is typed over must not take its field away.
  const [byPercent] = useState(() => new Set(members.filter(usesPercent).map((slot) => slot.id)));
  if (members.length === 0) return null;
  const rounds = roundCount(members);
  return (
    <Drawer
      open
      title={t('Superset')}
      subtitle={t('One set of each exercise in turn is a round, then the rest.')}
      onClose={onClose}
      footer={
        <button type="button" className="btn btn-secondary max-lg:w-full" onClick={onClose}>
          {t('Done')}
        </button>
      }
    >
      <WholeSuperset {...{ members, nameOf, onChange }} />
      {Array.from({ length: rounds }, (_, index) => (
        <Round key={index} {...{ members, nameOf, byPercent, onChange, index }} />
      ))}
      {rounds < MOST_ROUNDS && (
        <button
          type="button"
          className="btn btn-ghost btn-sm"
          onClick={() => onChange(setRoundCount(slotId, rounds + 1), t('add a round'))}
        >
          <Plus size={15} /> {t('Add round')}
        </button>
      )}
    </Drawer>
  );
}
