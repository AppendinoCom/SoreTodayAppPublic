import { ArrowLeft, Plus, Save } from 'lucide-react';
import type { RoutineFolder } from '../../api/types';
import { EffortField } from '../../editor/EffortField';
import { UndoRedo, type Steps } from '../../editor/UndoRedo';
import type { RoutineDocument, SlotDocument } from '../../editor/model';
import { WholeRule } from '../../editor/RuleField';
import { SelectField, TextAreaField, TextField } from '../../ui/Fields';
import { PageHeader, SectionCard } from '../../ui/States';
import type { DayEdit } from '../../editor/routine';
import { SlotList } from '../../editor/SlotList';
import { t } from '../../text/text';

export function RoutineEditorHeader({
  isNew,
  title,
  dirty,
  steps,
  saving,
  onBack,
  onSave,
}: {
  isNew: boolean;
  title: string;
  dirty: boolean;
  steps: Steps;
  saving: boolean;
  onBack: () => void;
  onSave: () => void;
}) {
  return (
    <PageHeader
      overline={isNew ? t('New routine') : t('Edit routine')}
      title={title.trim() || t('Untitled routine')}
      back={
        <button
          type="button"
          className="link inline-flex items-center gap-1 text-sm"
          onClick={onBack}
        >
          <ArrowLeft size={14} /> {t('All routines')}
        </button>
      }
      actions={
        <>
          <UndoRedo steps={steps} />
          <button
            type="button"
            className="btn btn-primary"
            disabled={!dirty || saving || !title.trim()}
            onClick={onSave}
          >
            <Save size={15} /> {saving ? t('Saving…') : t('Save')}
          </button>
        </>
      }
    />
  );
}

export function RoutineDetailsCard({
  draft,
  folderId,
  folders,
  onName,
  onNote,
  onProgression,
  onEffort,
  onFolder,
}: {
  draft: RoutineDocument;
  folderId: string | null;
  folders: RoutineFolder[];
  onName: (name: string) => void;
  onNote: (note: string) => void;
  onProgression: (rule: string) => void;
  onEffort: (effort: string) => void;
  onFolder: (id: string | null) => void;
}) {
  return (
    <SectionCard title={t('Routine details')}>
      <div className="grid gap-3 sm:grid-cols-2">
        <TextField
          label={t('Name')}
          value={draft.name}
          onChange={(event) => onName(event.target.value)}
        />
        <div>
          <span className="label">{t('Progression')}</span>
          <WholeRule what="routine" rule={draft.progression} onPick={onProgression} />
        </div>
        <SelectField
          label={t('Folder')}
          value={folderId ?? ''}
          options={[
            { value: '', label: t('No folder') },
            ...folders.map((folder) => ({ value: folder.id, label: folder.name })),
          ]}
          onChange={(event) => onFolder(event.target.value || null)}
        />
        <div>
          <span className="label">{t('Effort tracking')}</span>
          <EffortField value={draft.effort} onPick={onEffort} />
        </div>
      </div>
      <RoutineNoteField note={draft.note ?? ''} onNote={onNote} />
    </SectionCard>
  );
}

function RoutineNoteField(props: { note: string; onNote: (note: string) => void }) {
  return (
    <div className="mt-3">
      <TextAreaField
        label={t('Note')}
        placeholder={t('Shown at the top of every workout of this routine')}
        rows={2}
        maxLength={2000}
        value={props.note}
        onChange={(event) => props.onNote(event.target.value)}
      />
    </div>
  );
}

export function RoutineExercisesCard({
  draft,
  exerciseName,
  onAdd,
  onChange,
  onEditSlot,
  onReplaceSlot,
  onAddToSuperset,
}: {
  draft: RoutineDocument;
  exerciseName: (id: string) => string;
  onAdd: () => void;
  onChange: DayEdit;
  onEditSlot: (slot: SlotDocument) => void;
  onReplaceSlot: (slot: SlotDocument) => void;
  onAddToSuperset: (slot: SlotDocument) => void;
}) {
  return (
    <SectionCard
      title={t('Exercises')}
      description={t('Tap an exercise to edit its sets. Changes save when you press Save.')}
      actions={
        <button type="button" className="btn btn-secondary btn-sm" onClick={onAdd}>
          <Plus size={15} /> {t('Add exercise')}
        </button>
      }
    >
      <SlotList
        routine={draft}
        onChange={onChange}
        onEditSlot={onEditSlot}
        onReplaceSlot={onReplaceSlot}
        onAddToSuperset={onAddToSuperset}
        exerciseName={exerciseName}
      />
    </SectionCard>
  );
}
