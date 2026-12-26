import { ArrowLeft, Redo2, Undo2 } from 'lucide-react';
import type { ReactNode } from 'react';
import { Menu, type MenuItem } from '../../ui/Menu';
import { cn } from '../../ui/cn';
import { PageHeader } from '../../ui/States';
import { Status } from '../../ui/Status';
import type { DraftHistory } from '../useDraftHistory';
import { rich } from '../../text/rich';
import { t } from '../../text/text';

const MAC = typeof navigator !== 'undefined' && navigator.platform.startsWith('Mac');
const keys = (letter: string, shift = false) =>
  MAC
    ? `${shift ? '⇧' : ''}⌘${letter}`
    : shift
      ? t('Ctrl+Shift+{letter}', { letter })
      : t('Ctrl+{letter}', { letter });

function HistoryButtons<T>({ history }: { history: DraftHistory<T> }) {
  const { undoLabel, redoLabel } = history;
  const undoText = undoLabel ? t('Undo: {change}', { change: undoLabel }) : t('Undo');
  const redoText = redoLabel ? t('Redo: {change}', { change: redoLabel }) : t('Redo');
  return (
    <>
      <button
        type="button"
        className={cn('btn btn-ghost max-w-64', undoLabel && 'wide:min-w-24 wide:shrink-[3]')}
        disabled={undoLabel === null}
        aria-label={undoText}
        title={`${undoText} (${keys('Z')})`}
        onClick={history.undo}
      >
        <Undo2 size={15} className="shrink-0" />
        <span className="truncate max-wide:hidden">{undoText}</span>
      </button>
      <button
        type="button"
        className="btn btn-ghost btn-icon"
        disabled={redoLabel === null}
        aria-label={redoText}
        title={`${redoText} (${keys('Z', true)})`}
        onClick={history.redo}
      >
        <Redo2 size={15} />
      </button>
    </>
  );
}

function SavedStatus({ dirty }: { dirty: boolean }) {
  return (
    <Status tone={dirty ? 'warn' : 'quiet'} className="mr-1">
      <span>
        {dirty
          ? rich('Unsaved<rest> changes</rest>', {
              rest: (text) => <span className="max-wide:sr-only">{text}</span>,
            })
          : t('Saved')}
      </span>
    </Status>
  );
}

/** The editor's line in the top bar: where it is, whether it is saved, back and forth, Save. */
export function EditorBar<T>({
  title,
  backLabel,
  history,
  saving,
  canSave,
  more,
  moreNote,
  children,
  onBack,
  onSave,
}: {
  title: string;
  backLabel: string;
  history: DraftHistory<T>;
  saving: boolean;
  canSave: boolean;
  more?: readonly MenuItem[];
  /** Under the menu: why something in it is off. */
  moreNote?: string | undefined;
  children?: ReactNode;
  onBack: () => void;
  onSave: () => void;
}) {
  return (
    <PageHeader
      oneLine
      title={title}
      back={
        <button type="button" className="link inline-flex items-center gap-1" onClick={onBack}>
          <ArrowLeft size={13} />
          <span className="max-[1000px]:sr-only">{backLabel}</span>
        </button>
      }
      actions={
        <>
          <SavedStatus dirty={history.dirty} />
          <HistoryButtons history={history} />
          {children}
          {more && <Menu label={t('More')} items={more} note={moreNote} />}
          <button
            type="button"
            className="btn btn-primary"
            disabled={!canSave || saving}
            title={`${t('Save')} (${keys('S')})`}
            onClick={onSave}
          >
            {saving ? t('Saving…') : t('Save')}
          </button>
        </>
      }
    />
  );
}
