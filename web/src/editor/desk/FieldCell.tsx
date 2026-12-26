import { TextCell } from '../../ui/TextCell';
import type { Loose, PlannedSet } from '../model';
import type { SetField } from './setFields';
import { t } from '../../text/text';

/** A field of a set to type into, with what its value comes to under it. */
export function FieldCell({
  set,
  field,
  about,
  autoFocus,
  onPatch,
}: {
  set: PlannedSet;
  field: SetField;
  about: string;
  autoFocus?: boolean;
  onPatch: (patch: Loose) => void;
}) {
  const value = (set as Loose)[field.key];
  const note = field.note?.(value);
  return (
    <>
      <TextCell
        boxed
        autoFocus={autoFocus}
        value={field.show ? field.show(value) : value == null ? '' : String(value)}
        label={t('{label} of {about}', { label: field.label, about })}
        placeholder={field.placeholder ?? field.label}
        isValid={(text) => field.read(text) !== undefined}
        onCommit={(text) => onPatch({ [field.key]: field.read(text) })}
      />
      {note && (
        // Wider than its field it runs on under the next one, never cut from its unit.
        <span className="block whitespace-nowrap px-1.5 text-xs tabular-nums text-mu">{note}</span>
      )}
    </>
  );
}
