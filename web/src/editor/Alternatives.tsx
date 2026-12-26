import { ArrowDown, ArrowUp, Plus, X } from 'lucide-react';
import type { ReactNode } from 'react';
import { ExerciseThumb } from '../catalog/ExercisePicture';
import { useExerciseCatalog } from '../catalog/useExerciseCatalog';
import type { SlotDocument } from './model';
import type { OnSlotChange } from './slotPatches';
import { movedItem, substitutesOf, withSubstitutes } from './substitutes';
import { t } from '../text/text';

function RowButton({
  label,
  disabled,
  onClick,
  children,
}: {
  label: string;
  disabled?: boolean;
  onClick: () => void;
  children: ReactNode;
}) {
  return (
    <button
      type="button"
      className="btn btn-ghost p-1 max-lg:p-2"
      aria-label={label}
      title={label}
      disabled={disabled}
      onClick={onClick}
    >
      {children}
    </button>
  );
}

function AlternativeRow({
  id,
  at,
  ids,
  onIds,
}: {
  id: string;
  at: number;
  ids: readonly string[];
  onIds: (ids: readonly string[], what: string) => void;
}) {
  const catalog = useExerciseCatalog();
  const name = catalog.nameOf(id);
  const move = (to: number) =>
    onIds(movedItem(ids, at, to), t('move the alternative {name}', { name }));
  const others = ids.filter((other) => other !== id);
  return (
    <li className="flex items-center gap-2 py-1 text-[13px]">
      <ExerciseThumb exercise={catalog.byId.get(id)} />
      <span className="min-w-0 flex-1 truncate" title={name}>
        {name}
      </span>
      <RowButton
        label={t('Move {name} up', { name })}
        disabled={at === 0}
        onClick={() => move(at - 1)}
      >
        <ArrowUp size={13} />
      </RowButton>
      <RowButton
        label={t('Move {name} down', { name })}
        disabled={at === ids.length - 1}
        onClick={() => move(at + 1)}
      >
        <ArrowDown size={13} />
      </RowButton>
      <RowButton
        label={t('Remove {name} from the alternatives', { name })}
        onClick={() => onIds(others, t('remove the alternative {name}', { name }))}
      >
        <X size={13} />
      </RowButton>
    </li>
  );
}

/** What may be done instead of the exercise, the first choice first. */
export function Alternatives({
  slot,
  onChange,
  onAdd,
  heading = 'desk-label',
}: {
  slot: SlotDocument;
  onChange: OnSlotChange;
  onAdd: () => void;
  heading?: string;
}) {
  const usual = useExerciseCatalog().byId.get(slot.exercise ?? '')?.substitution_ids ?? [];
  const ids = substitutesOf(slot, usual);
  const set = (next: readonly string[] | null, what: string) =>
    onChange(withSubstitutes(next), what);
  return (
    <>
      <h3 className={heading}>
        {t('Alternatives')}
        <button
          type="button"
          className="btn btn-ghost btn-sm ml-auto px-1.5 py-0.5"
          onClick={onAdd}
        >
          <Plus size={13} /> {t('Add')}
        </button>
      </h3>
      <ul>
        {ids.map((id, at) => (
          <AlternativeRow key={id} id={id} at={at} ids={ids} onIds={set} />
        ))}
      </ul>
      {ids.length === 0 && <p className="text-[13px] text-mu">{t('None.')}</p>}
      {slot.subs !== undefined && usual.length > 0 && (
        <button
          type="button"
          className="link mt-1 text-[13px]"
          onClick={() => set(null, t('use the usual alternatives'))}
        >
          {t('Use the exercise’s usual ones')}
        </button>
      )}
    </>
  );
}
