import type { Program } from '../../api/types';
import type { ProgramDocument } from '../../editor/model';
import { weekCountOf } from '../../editor/programResolve';
import type { Trained } from '../../editor/trained';
import { withoutWeekKeys } from '../../editor/weekKeys';
import { jsonEqual } from '../../lib/json';
import { t } from '../../text/text';

/** The plan as it was brought in, and why it cannot be gone back to where the log is in the way. */
export interface ImportedVersion {
  document: ProgramDocument;
  blocked: string | null;
}

/** What of the log the imported version has no place for; null for nothing. */
function lostIn(document: ProgramDocument, draft: ProgramDocument, trained: Trained) {
  const days = new Set(document.days.map((day) => day.id));
  if (trained.day_ids.some((id) => !days.has(id) && draft.days.some((day) => day.id === id)))
    return t('The imported version lacks a day you have trained.');
  if (Math.max(1, weekCountOf(document)) < trained.week)
    return t('The imported version ends before week {week}, which you have trained.', {
      week: trained.week,
    });
  return null;
}

/** The version `draft` was brought in as; null for the lifter's own plan and one never changed. */
export function importedVersionOf(
  { id, original }: Pick<Program, 'id' | 'original'>,
  draft: ProgramDocument,
  trained: Trained,
): ImportedVersion | null {
  if (!original) return null;
  const document = { ...(original as unknown as ProgramDocument), id };
  if (jsonEqual(document, withoutWeekKeys(draft))) return null;
  return { document, blocked: lostIn(document, draft, trained) };
}
