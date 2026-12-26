import { TrendingDown } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import type { CatalogExercise, PlanWeekVolume } from '../../api/types';
import { OwnExerciseDialog } from '../../catalog/OwnExerciseDialog';
import { asCatalogExercise, blankOwnExercise } from '../../catalog/ownExercise';
import { ExercisePicker } from '../ExercisePicker';
import type { SlotDocument } from '../model';
import { withMaxOf } from '../percent';
import { SupersetRounds } from '../SupersetRounds';
import { substitutesOf, withSubstitutes } from '../substitutes';
import { AcrossWeeks } from './AcrossWeeks';
import { addExercise, addToSupersetOf, slotActions } from './deskActions';
import { DayInspector } from './DayInspector';
import { DayPane } from './DayPane';
import { DayTable } from './DayTable';
import { QuickAdd } from './QuickAdd';
import { SlotInspector } from './SlotInspector';
import { useDesk } from './useDesk';
import { usePlanVolume } from './usePlanVolume';
import { Workbench } from './Workbench';
import { t } from '../../text/text';

/** What the library was opened for. */
type Picking =
  { kind: 'add' } | { kind: 'replace' | 'join' | 'alternative' | 'max'; slot: SlotDocument } | null;

const PICK_TITLE = {
  add: t('Add exercises'),
  replace: t('Replace exercise'),
  join: t('Add exercise to superset'),
  alternative: t('Add alternatives'),
  max: t('1RM of another exercise'),
};

function DeskPicker({ picking, onClose }: { picking: Picking; onClose: () => void }) {
  const desk = useDesk();
  if (picking === null) return null;
  const onPick = (exercise: CatalogExercise) => {
    if (picking.kind === 'add') return addExercise(desk, exercise);
    // The slot as it is now: several alternatives may be added one after another.
    const slot = desk.day.slots?.find((entry) => entry.id === picking.slot.id) ?? picking.slot;
    if (picking.kind === 'replace') {
      slotActions(desk, slot).replace(exercise);
      return onClose();
    }
    if (picking.kind === 'join') {
      addToSupersetOf(desk, slot, exercise);
      return onClose();
    }
    if (picking.kind === 'max') {
      desk.editSlot(
        slot.id,
        withMaxOf(exercise.id),
        t('change the maximum of {name}', { name: desk.nameOf(slot) }),
      );
      return onClose();
    }
    const ids = substitutesOf(slot, desk.exerciseOf(slot)?.substitution_ids ?? []);
    if (ids.includes(exercise.id) || exercise.id === slot.exercise) return;
    desk.editSlot(
      slot.id,
      withSubstitutes([...ids, exercise.id]),
      t('add the alternative {name}', { name: exercise.name }),
    );
  };
  return (
    <ExercisePicker
      open
      title={PICK_TITLE[picking.kind]}
      stayOpen={picking.kind === 'add' || picking.kind === 'alternative'}
      onPick={onPick}
      onClose={onClose}
    />
  );
}

/** Opens the week's sets in the detail pane, and says when a muscle falls behind. */
function SummaryButton({ volume }: { volume: PlanWeekVolume | undefined }) {
  const desk = useDesk();
  const drops = volume?.drops.length ?? 0;
  return (
    <button
      type="button"
      className="link inline-flex items-center gap-1"
      onClick={() => {
        desk.select(null);
        desk.setDetailOpen(true);
      }}
    >
      {drops > 0 && <TrendingDown size={12} className="text-am" aria-hidden />}
      {drops > 0
        ? t('{count, plural, one{{count} muscle drops} other{{count} muscles drop}}', {
            count: drops,
          })
        : t('Sets per muscle')}
    </button>
  );
}

function DayView({
  volume,
  onRounds,
  onPicking,
}: {
  volume: PlanWeekVolume | undefined;
  onRounds: (slotId: string) => void;
  onPicking: (picking: Picking) => void;
}) {
  const desk = useDesk();
  const [typing, setTyping] = useState(false);
  const [creating, setCreating] = useState<string | null>(null);
  const count = desk.day.slots?.length ?? 0;
  return (
    <DayPane
      volume={volume}
      summary={<SummaryButton volume={volume} />}
      onEmptyRow={() => setTyping(true)}
      onLibrary={() => onPicking({ kind: 'add' })}
    >
      {count > 0 && (
        <DayTable
          onReplace={(slot) => onPicking({ kind: 'replace', slot })}
          onJoin={(slot) => onPicking({ kind: 'join', slot })}
          onRounds={onRounds}
        />
      )}
      {count === 0 && !typing && (
        <p className="border-t border-line py-4 text-[13.5px] text-mu">
          {desk.kind === 'program' ? t('No exercises, a rest day.') : t('No exercises yet.')}
        </p>
      )}
      {typing && (
        <QuickAdd
          onAdd={(exercise) => addExercise(desk, exercise)}
          onCreate={setCreating}
          onClose={() => setTyping(false)}
        />
      )}
      {creating !== null && (
        <OwnExerciseDialog
          initial={{ ...blankOwnExercise, name: creating }}
          onClose={() => setCreating(null)}
          onSaved={(exercise) => {
            setCreating(null);
            addExercise(desk, asCatalogExercise(exercise));
          }}
        />
      )}
    </DayPane>
  );
}

/** The panes of the editor, the same for a program and for a routine without its plan pane. */
export function Desk({
  notice,
  plan,
  aboutDay,
}: {
  notice?: ReactNode;
  plan: ReactNode | null;
  /** Fields of the page's own over the ones of the day, such as the routine's folder. */
  aboutDay?: ReactNode;
}) {
  const desk = useDesk();
  const [picking, setPicking] = useState<Picking>(null);
  const [roundsOf, setRoundsOf] = useState<string | null>(null);
  const { weeks, isError } = usePlanVolume(desk.program);
  const volume = weeks.find((week) => week.week_number === desk.week);
  const { slot } = desk;
  return (
    <>
      <Workbench
        notice={notice}
        plan={plan}
        detailOpen={desk.detailOpen}
        detail={
          slot ? (
            <SlotInspector
              slot={slot}
              onReplace={() => setPicking({ kind: 'replace', slot })}
              onPickMax={() => setPicking({ kind: 'max', slot })}
              onAddAlternative={() => setPicking({ kind: 'alternative', slot })}
              onRounds={() => setRoundsOf(slot.id)}
            />
          ) : (
            <DayInspector volume={volume} isError={isError}>
              {aboutDay}
            </DayInspector>
          )
        }
      >
        {desk.across && slot ? (
          <AcrossWeeks slot={slot} />
        ) : (
          <DayView volume={volume} onRounds={setRoundsOf} onPicking={setPicking} />
        )}
      </Workbench>
      <DeskPicker picking={picking} onClose={() => setPicking(null)} />
      {roundsOf !== null && (
        <SupersetRounds
          day={desk.day}
          slotId={roundsOf}
          nameOf={desk.nameOf}
          onChange={desk.editDay}
          onClose={() => setRoundsOf(null)}
        />
      )}
    </>
  );
}
