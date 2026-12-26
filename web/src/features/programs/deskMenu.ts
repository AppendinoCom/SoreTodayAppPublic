import type { CheckView } from '../../planCheck/DraftCheck';
import type { MenuItem } from '../../ui/Menu';
import type { ResetToImported } from './useResetToImported';
import { t } from '../../text/text';

/** What the program's desk has open over it. */
export type DeskDialog = 'techniques' | 'schedule' | 'settings' | { week: number } | null;

const resetItem = (reset: ResetToImported | null): MenuItem[] =>
  reset === null
    ? []
    : [
        {
          label: t('Reset to the imported version'),
          disabled: reset.ask === undefined,
          onSelect: () => reset.ask?.(),
        },
      ];

/**
 * The menu of the program's bar. The check and the schedule are in it only where the bar has no
 * room for them, and the check only until it is open: the bar then has the way back.
 */
export function deskMenu({
  view,
  isWide,
  reset,
  onDialog,
  onExport,
}: {
  view: CheckView;
  isWide: boolean;
  reset: ResetToImported | null;
  onDialog: (dialog: DeskDialog) => void;
  onExport: () => void;
}): MenuItem[] {
  const isCheckHere = !isWide && view.has && !view.isOpen;
  return [
    ...(isCheckHere ? [{ label: t('Plan check'), onSelect: () => view.show(true) }] : []),
    ...(isWide ? [] : [{ label: t('Schedule…'), onSelect: () => onDialog('schedule') }]),
    { label: t('Program settings…'), ruled: !isWide, onSelect: () => onDialog('settings') },
    { label: t('Techniques…'), onSelect: () => onDialog('techniques') },
    { label: t('Export'), ruled: true, onSelect: onExport },
    ...resetItem(reset),
  ];
}
