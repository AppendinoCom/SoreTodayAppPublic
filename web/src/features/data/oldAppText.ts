import { ApiProblem } from '../../api/client';
import type { Rejection } from './importText';
import { t } from '../../text/text';

/** Whether a parsed file is an export of the old SoreToday app: its program and all its weeks. */
export function isOldAppExport(value: unknown): boolean {
  const program = isRecord(value) ? value['program'] : null;
  return isRecord(program) && 'program_name' in program && isRecord(program['weeks']);
}

const isRecord = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

/** What the file is instead, when it can be told, and where it goes. */
function otherFile(parsed: unknown): string {
  if (isRecord(parsed)) {
    if ('program_name' in parsed)
      return t(
        'This file holds only a program. Import it on the Programs page with “Import plan”.',
      );
    if (parsed['format'] === 'soretoday.backup')
      return t('This is a backup of this app. Restore it with “Import backup” in Settings.');
    if (parsed['format'] === 'soretoday.plan')
      return t('This is a shared plan. Import it on the Programs page with “Import plan”.');
  }
  return t(
    'This is not an export of the old SoreToday app. Pick the file saved by “Export progress”.',
  );
}

/** Why an export of the old app was not taken; `parsed` is undefined for a file that is no JSON. */
export function oldAppRejection(parsed: unknown, error: unknown): Rejection {
  const plain = (text: string): Rejection => ({ text, other: null });
  if (parsed === undefined || !(error instanceof ApiProblem))
    return plain(t('The file could not be read. Pick the file saved by “Export progress”.'));
  switch (error.code) {
    case 'managed_by_coach':
      return plain(
        t('Your coach manages your training plan, and this file brings a program of its own.'),
      );
    case 'history_unreadable':
      return plain(t('The file holds something Sore Today cannot keep. Export it again.'));
    case 'not_an_old_app_export':
    case 'validation_failed':
      return plain(otherFile(parsed));
    default:
      return plain(error.message);
  }
}
