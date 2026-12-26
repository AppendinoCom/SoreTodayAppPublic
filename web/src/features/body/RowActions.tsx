import { Pencil, Trash2 } from 'lucide-react';

/** Editing and deleting of one logged value, named for a screen reader. */
export function RowActions({
  editLabel,
  removeLabel,
  onEdit,
  onRemove,
}: {
  /** "Edit the weigh-in of Mon, Dec 14". */
  editLabel: string;
  removeLabel: string;
  onEdit: () => void;
  onRemove: () => void;
}) {
  return (
    <span className="flex justify-end lg:-my-1.5">
      <button
        type="button"
        className="btn btn-ghost btn-icon text-mu"
        aria-label={editLabel}
        onClick={onEdit}
      >
        <Pencil size={15} />
      </button>
      <button
        type="button"
        className="btn btn-ghost btn-icon text-mu hover:text-rd"
        aria-label={removeLabel}
        onClick={onRemove}
      >
        <Trash2 size={15} />
      </button>
    </span>
  );
}
