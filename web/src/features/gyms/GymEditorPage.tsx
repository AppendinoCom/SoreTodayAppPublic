import { ArrowLeft, Copy, Trash2 } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { Navigate, useNavigate, useParams } from 'react-router-dom';
import type { EquipmentCatalogue, Gym } from '../../api/types';
import { DeleteGymDialog } from '../../gyms/DeleteGymDialog';
import { sameItems, type GymPreset } from '../../gyms/equipment';
import { gymPath } from '../../gyms/GymsSection';
import { useEquipment, useGyms, useGymWrites } from '../../gyms/useGyms';
import { useUnsavedWarning } from '../../lib/useUnsavedWarning';
import { cn } from '../../ui/cn';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { TextAreaField, TextField } from '../../ui/Fields';
import { Menu } from '../../ui/Menu';
import { PageColumns } from '../../ui/PageColumns';
import { ErrorState, PageHeader, PageLoader, SectionCard } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { EquipmentSection } from './EquipmentSection';
import { useGymEditor } from './useGymEditor';
import { WeightsSection } from './WeightsSection';
import { t } from '../../text/text';

const LIST = '/profile/gym';

/** Ready-made lists of equipment a new gym can begin with. */
function StartFrom({
  presets,
  items,
  onPick,
}: {
  presets: readonly GymPreset[];
  items: ReadonlySet<string>;
  onPick: (preset: GymPreset) => void;
}) {
  return (
    <SectionCard title={t('Start from')}>
      <ul className="grid gap-x-8 sm:grid-cols-2">
        {presets.map((preset) => {
          const picked = items.size > 0 && sameItems(items, preset.equipment);
          return (
            <li key={preset.id} className="border-b border-divider lg:border-line">
              <button
                type="button"
                aria-pressed={picked}
                className="w-full rounded-[7px] py-2 text-left outline-offset-2 lg:hover:bg-hover"
                onClick={() => onPick(preset)}
              >
                <span
                  className={cn(
                    'block text-[15px] font-medium lg:text-[13.5px]',
                    picked && 'text-acd',
                  )}
                >
                  {preset.name}
                </span>
                <span className="block text-xs text-mu lg:text-[12.5px]">{preset.hint}</span>
              </button>
            </li>
          );
        })}
      </ul>
    </SectionCard>
  );
}

interface EditorProps {
  gym: Gym | null;
  catalogue: EquipmentCatalogue;
}

type Editor = ReturnType<typeof useGymEditor>;

/** Leaving, saving, copying and deleting: what the page's buttons do. */
function useEditorActions(gym: Gym | null, editor: Editor) {
  const navigate = useNavigate();
  const writes = useGymWrites();
  const [leaving, setLeaving] = useState(false);
  const [deleting, setDeleting] = useState(false);
  const toList = () => navigate(LIST);
  const saving = writes.save.isPending || writes.save.isSuccess;
  useUnsavedWarning(editor.dirty && !saving);
  return {
    saving,
    busy: saving || writes.duplicate.isPending || writes.remove.isPending,
    back: () => (editor.dirty ? setLeaving(true) : toList()),
    save: () =>
      writes.save.mutate({ id: gym?.id ?? null, input: editor.input() }, { onSuccess: toList }),
    menu: gym && [
      {
        label: t('Duplicate'),
        icon: <Copy size={15} />,
        disabled: editor.dirty,
        onSelect: () =>
          writes.duplicate.mutate(gym.id, { onSuccess: (copy) => navigate(gymPath(copy.id)) }),
      },
      {
        label: t('Delete gym'),
        icon: <Trash2 size={15} />,
        danger: true,
        ruled: true,
        onSelect: () => setDeleting(true),
      },
    ],
    dialogs: (
      <>
        <ConfirmDialog
          open={leaving}
          title={t('Leave without saving?')}
          body={t('What you changed about this gym will be lost.')}
          confirmLabel={t('Leave')}
          onCancel={() => setLeaving(false)}
          onConfirm={toList}
        />
        <DeleteGymDialog
          gym={deleting ? gym : null}
          remove={writes.remove}
          onClose={() => setDeleting(false)}
          onDeleted={toList}
        />
      </>
    ),
  };
}

function EditorHeader({
  isNew,
  actions,
  onBack,
}: {
  isNew: boolean;
  actions: ReactNode;
  onBack: () => void;
}) {
  return (
    <PageHeader
      back={
        <button
          type="button"
          className="link inline-flex items-center gap-1 text-sm"
          onClick={onBack}
        >
          <ArrowLeft size={14} /> {t('Gyms')}
        </button>
      }
      title={isNew ? t('New gym') : t('Edit gym')}
      actions={actions}
    />
  );
}

function MainFields({ gym, catalogue, editor }: EditorProps & { editor: Editor }) {
  const { draft, change } = editor;
  return (
    <>
      <TextField
        label={t('Name')}
        className="max-w-sm"
        placeholder={t('Home, Fitness centre…')}
        maxLength={200}
        value={draft.name}
        onChange={(event) => change({ name: event.target.value })}
      />
      {!gym && (
        <StartFrom presets={catalogue.presets} items={draft.items} onPick={editor.startFrom} />
      )}
      <EquipmentSection
        categories={catalogue.categories}
        items={draft.items}
        onChange={(items) => change({ items })}
      />
    </>
  );
}

function SideFields({ catalogue, editor }: Pick<EditorProps, 'catalogue'> & { editor: Editor }) {
  const { draft, change, kinds } = editor;
  return (
    <>
      <WeightsSection
        kinds={kinds}
        weights={draft.weights}
        usual={catalogue.usual_weights}
        onChange={(weights) => change({ weights })}
      />
      <TextAreaField
        label={t('Note')}
        rows={3}
        placeholder={t('Opening hours, what is missing…')}
        maxLength={5000}
        value={draft.note}
        onChange={(event) => change({ note: event.target.value })}
      />
    </>
  );
}

function GymEditor({ gym, catalogue }: EditorProps) {
  const desktop = useDesktop();
  const editor = useGymEditor(gym, catalogue);
  const actions = useEditorActions(gym, editor);
  const buttons = (
    <>
      {actions.menu && <Menu label={t('More actions')} items={actions.menu} />}
      <button
        type="button"
        className="btn btn-primary"
        disabled={!editor.dirty || actions.busy}
        onClick={actions.save}
      >
        {actions.saving ? t('Saving…') : t('Save')}
      </button>
    </>
  );
  return (
    <>
      <EditorHeader isNew={!gym} actions={desktop && buttons} onBack={actions.back} />
      <PageColumns
        main={<MainFields {...{ gym, catalogue, editor }} />}
        aside={
          <>
            <SideFields {...{ catalogue, editor }} />
            {!desktop && <div className="flex items-center justify-end gap-2">{buttons}</div>}
          </>
        }
      />
      {actions.dialogs}
    </>
  );
}

/** A new gym, or one of the lifter's: its name, equipment, weights and note. */
export function GymEditorPage() {
  const { gymId } = useParams();
  const gyms = useGyms();
  const equipment = useEquipment();
  const failed = [gyms, equipment].find((query) => query.isError && !query.data);
  if (failed) return <ErrorState error={failed.error} onRetry={() => void failed.refetch()} />;
  if (!gyms.data || !equipment.data) return <PageLoader label={t('Loading gym…')} />;
  const gym = gyms.data.gyms.find(({ id }) => id === gymId);
  if (gymId && !gym) return <Navigate to={LIST} replace />;
  return <GymEditor key={gymId ?? 'new'} gym={gym ?? null} catalogue={equipment.data} />;
}
