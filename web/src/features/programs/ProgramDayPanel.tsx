import { Plus } from 'lucide-react';
import { lowerUnit, planUnitOf } from '../../editor/planUnit';
import type { ProgramDocument, SlotDocument } from '../../editor/model';
import { AcrossDrawer } from '../../editor/AcrossDrawer';
import { scopeText } from '../../editor/reach';
import { programTechniques } from '../../editor/techniques';
import type { MenuItem } from '../../ui/Menu';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { weekCountOf } from '../../editor/programResolve';
import { WholeRule } from '../../editor/RuleField';
import { SlotEditor } from '../../editor/SlotEditor';
import { changeSlot } from '../../editor/slotPatches';
import { SlotList } from '../../editor/SlotList';
import { TextField } from '../../ui/Fields';
import { SectionCard } from '../../ui/States';
import { useDayPanel, type DayPanelDeps } from './useDayPanel';
import { countOfExercises } from '../../text/counts';
import { t } from '../../text/text';

const PICK_TITLE = {
  add: t('Add an exercise'),
  replace: t('Replace exercise'),
  join: t('Add exercise to superset'),
};

interface ProgramDayPanelProps extends DayPanelDeps {
  exerciseName: (id: string) => string;
}

function DayFields({ panel }: { panel: ReturnType<typeof useDayPanel> }) {
  return (
    <div className="mb-4 grid gap-3 sm:grid-cols-2">
      <TextField
        label={t('Day name')}
        value={panel.resolved.name}
        onChange={(event) => panel.editName(event.target.value)}
      />
      <div>
        <span className="label">{t('Progression rule for this day')}</span>
        <WholeRule what="day" rule={panel.baseDay.progression} onPick={panel.editProgression} />
      </div>
    </div>
  );
}

type Panel = ReturnType<typeof useDayPanel>;

/** The other days of the program as places to move to. */
const otherDays = (
  program: ProgramDocument,
  dayId: string,
  onMove: (day: { id: string; name: string }) => void,
): MenuItem[] =>
  program.days
    .filter((day) => day.id !== dayId)
    .map((day) => ({
      label: t('Move to {name}', { name: day.name }),
      onSelect: () => onMove(day),
    }));

/** What else can be done with an exercise of a program: seen through the weeks, or another day. */
function slotItems(
  program: ProgramDocument,
  dayId: string,
  panel: Panel,
  slot: SlotDocument,
  name: string,
) {
  const word = lowerUnit(planUnitOf(program));
  const across: MenuItem = {
    label: t('Across {word, select, cycle{cycles} other{weeks}}', { word }),
    onSelect: () => panel.setAcrossId(slot.id),
  };
  const days = otherDays(program, dayId, (day) => panel.moveToDay(slot, name, day));
  return [...(weekCountOf(program) > 1 ? [across] : []), ...days];
}

/** The drawers over the day: an exercise, the same through the weeks, and the library. */
function DayDrawers({
  program,
  exerciseName,
  panel,
}: Pick<ProgramDayPanelProps, 'program' | 'exerciseName'> & { panel: Panel }) {
  const { editingSlot: slot, acrossId } = panel;
  const name = slot?.exercise ? exerciseName(slot.exercise) : '';
  return (
    <>
      <SlotEditor
        open={slot !== null}
        slot={slot}
        exerciseName={name}
        whole={{ what: 'day', rule: panel.baseDay.progression }}
        withAlternatives
        techniques={{
          list: programTechniques(program),
          create: (technique) => slot && panel.addTechnique(slot.id, technique),
        }}
        onClose={panel.closeSlot}
        onChange={(next) => slot && panel.changeSlot(slot, next, name)}
        onLateChange={(id, change) =>
          panel.transform(
            changeSlot(id, change),
            name
              ? t('change the session of {name}', { name })
              : t('change the session of an exercise'),
          )
        }
      />
      {acrossId !== null && (
        <AcrossDrawer
          at={panel.across}
          slotId={acrossId}
          week={panel.week}
          nameOf={exerciseName}
          onWeek={(week) => {
            panel.setAcrossId(null);
            panel.editWeekOf(acrossId, week);
          }}
          onClose={() => panel.setAcrossId(null)}
        />
      )}
      <ExercisePicker
        open={panel.picker !== null}
        title={PICK_TITLE[panel.picker?.kind ?? 'add']}
        onClose={() => panel.setPicker(null)}
        onPick={panel.pickExercise}
      />
    </>
  );
}

export function ProgramDayPanel(props: ProgramDayPanelProps) {
  const { program, dayId, scope, weeks, exerciseName } = props;
  const panel = useDayPanel(props);
  const count = panel.resolved.slots?.length ?? 0;
  const editing = scopeText(scope, weeks, planUnitOf(program));
  return (
    <SectionCard
      title={panel.resolved.name}
      description={`${countOfExercises(count)} · ${t('editing {weeks}', { weeks: editing })}`}
      actions={
        <button
          type="button"
          className="btn btn-secondary btn-sm"
          onClick={() => panel.setPicker({ kind: 'add' })}
        >
          <Plus size={15} /> {t('Add exercise')}
        </button>
      }
    >
      <DayFields panel={panel} />
      <SlotList
        routine={panel.resolved}
        unit={planUnitOf(program)}
        onChange={panel.transform}
        onEditSlot={panel.openSlot}
        onReplaceSlot={panel.pickSlot}
        onAddToSuperset={panel.pickForSuperset}
        exerciseName={exerciseName}
        more={(slot) => slotItems(program, dayId, panel, slot, exerciseName(slot.exercise ?? ''))}
        moreOfSuperset={(members) =>
          otherDays(program, dayId, (day) => panel.supersetToDay(members, day))
        }
      />
      <DayDrawers {...{ program, exerciseName, panel }} />
    </SectionCard>
  );
}
