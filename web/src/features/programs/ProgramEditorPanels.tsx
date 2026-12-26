import { useState } from 'react';
import type { ProgramDocument } from '../../editor/model';
import { scopeWeeks } from '../../editor/reach';
import { weekCountOf, type WeekScope } from '../../editor/programResolve';
import type { DraftHistory } from '../../editor/useDraftHistory';
import { SectionCard } from '../../ui/States';
import { ProgramDayPanel } from './ProgramDayPanel';
import { ProgramDaysBar, ProgramMetaCard, ProgramWeeksCard } from './ProgramEditorCards';
import { t } from '../../text/text';

/** The exercise the page was asked to open, until it is. */
interface OpenSlot {
  slotId: string | null;
  onSlotOpened: () => void;
}

function DayArea({
  draft,
  selectedDayId,
  scope,
  weeks,
  onWeek,
  exerciseName,
  history,
  slotId,
  onSlotOpened,
}: {
  draft: ProgramDocument;
  selectedDayId: string;
  scope: WeekScope;
  /** The weeks a change goes to. */
  weeks: WeekScope | number[];
  onWeek: (week: number) => void;
  exerciseName: (id: string) => string;
  history: DraftHistory<ProgramDocument>;
} & OpenSlot) {
  if (!selectedDayId) {
    return (
      <SectionCard>
        <p className="text-sm text-mu">
          {t('No days yet. Add a day to start building the program.')}
        </p>
      </SectionCard>
    );
  }
  return (
    <ProgramDayPanel
      key={selectedDayId}
      program={draft}
      dayId={selectedDayId}
      {...{ scope, weeks, onWeek, slotId, onSlotOpened }}
      exerciseName={exerciseName}
      onEdit={history.edit}
    />
  );
}

export function ProgramEditorPanels({
  draft,
  scope,
  days,
  selectedDayId,
  exerciseName,
  history,
  setScope,
  setDayId,
  onAddWeeks,
  onOpenSettings,
  onAddDay,
  onDuplicateDay,
  onRemoveDay,
  slotId,
  onSlotOpened,
}: {
  draft: ProgramDocument;
  scope: WeekScope;
  days: Array<{ id: string; name: string }>;
  selectedDayId: string;
  exerciseName: (id: string) => string;
  history: DraftHistory<ProgramDocument>;
  setScope: (scope: WeekScope) => void;
  setDayId: (id: string) => void;
  onAddWeeks: (count: number) => void;
  onOpenSettings: () => void;
  onAddDay: () => void;
  onDuplicateDay: () => void;
  /** False for a day the log holds in place. */
  onRemoveDay: false | (() => void);
} & OpenSlot) {
  const [onwards, setOnwards] = useState(false);
  return (
    <div className="space-y-4">
      <ProgramMetaCard program={draft} onEdit={history.edit} />
      <ProgramWeeksCard
        program={draft}
        scope={scope}
        onScope={setScope}
        onwards={onwards}
        onOnwards={setOnwards}
        onAddWeeks={onAddWeeks}
        onOpenSettings={onOpenSettings}
      />
      <ProgramDaysBar
        days={days}
        selectedId={selectedDayId}
        onSelect={setDayId}
        onAdd={onAddDay}
        onDuplicate={onDuplicateDay}
        onRemove={onRemoveDay}
      />
      <DayArea
        {...{ draft, selectedDayId, scope, exerciseName, history, slotId, onSlotOpened }}
        weeks={scopeWeeks(scope, onwards, weekCountOf(draft))}
        onWeek={setScope}
      />
    </div>
  );
}
