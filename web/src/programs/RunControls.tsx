import { Pause, Play } from 'lucide-react';
import { useState } from 'react';
import type { ProgramRunView } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { lowerRunName, type PlanUnit } from '../editor/planUnit';
import { todayString } from '../lib/format';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import { Menu, type MenuItem } from '../ui/Menu';
import { useRunDays } from './runDays';
import { nextCycleQuestion, restartQuestion, type RunQuestion } from './runText';
import { usePlanUnit } from './useProgramDocuments';
import { useRunWrites, type RunWrites } from './useRunWrites';
import { t } from '../text/text';

/** A question over the page; `onYes` does it. */
export function RunConfirm({
  question,
  danger = false,
  busy,
  onYes,
  onClose,
}: {
  question: RunQuestion;
  danger?: boolean;
  busy: boolean;
  onYes: () => void;
  onClose: () => void;
}) {
  return (
    <ConfirmDialog
      open
      title={question.title}
      body={question.body}
      confirmLabel={question.confirm}
      danger={danger}
      busy={busy}
      onConfirm={onYes}
      onCancel={onClose}
    />
  );
}

/** Starts the cycle after this one, once asked. */
export function NextCycleButton({ programId, cycle }: { programId: string; cycle: number }) {
  const { nextCycle } = useRunWrites();
  const unit = usePlanUnit(programId);
  const [asked, setAsked] = useState(false);
  return (
    <>
      <button type="button" className="btn btn-primary" onClick={() => setAsked(true)}>
        <Play size={15} aria-hidden /> {t('Start {run}', { run: lowerRunName(unit, cycle + 1) })}
      </button>
      {asked && (
        <RunConfirm
          question={nextCycleQuestion(unit, cycle)}
          busy={nextCycle.isPending}
          onYes={() => nextCycle.mutate(programId, { onSettled: () => setAsked(false) })}
          onClose={() => setAsked(false)}
        />
      )}
    </>
  );
}

interface RunControlsProps {
  run: ProgramRunView;
  writes: RunWrites;
  /** Of the account the pages show, not of a client looked at from the coach's own. */
  isOwn: boolean;
}

type Asked = 'next' | 'restart' | null;

/** Asks before the next cycle starts or this one starts over. */
function Question({
  asked,
  writes,
  programId,
  cycle,
  unit,
  logged,
  onClose,
}: {
  asked: Asked;
  writes: RunWrites;
  programId: string;
  cycle: number;
  unit: PlanUnit;
  logged: number;
  onClose: () => void;
}) {
  const close = { onSettled: onClose };
  return (
    <>
      {asked === 'next' && (
        <RunConfirm
          question={nextCycleQuestion(unit, cycle)}
          busy={writes.nextCycle.isPending}
          onYes={() => writes.nextCycle.mutate(programId, close)}
          onClose={onClose}
        />
      )}
      {asked === 'restart' && (
        <RunConfirm
          danger
          question={restartQuestion(unit, cycle, logged)}
          busy={writes.restart.isPending}
          onYes={() => writes.restart.mutate({ programId, cycle }, close)}
          onClose={onClose}
        />
      )}
    </>
  );
}

/** Pausing the run followed, and in the menu running it again, starting it over and leaving it. */
export function RunControls({ run, writes, isOwn }: RunControlsProps) {
  const { activeClient } = useAuth();
  const mayRestart = isOwn && !activeClient;
  const { program_id: programId, cycle } = run;
  const unit = usePlanUnit(isOwn ? programId : null);
  const logged = useRunDays(isOwn ? programId : null).data?.logged_workouts ?? 0;
  const [asked, setAsked] = useState<Asked>(null);
  const waits = run.paused_at !== null || run.started_at.slice(0, 10) > todayString();
  const items: MenuItem[] = [
    {
      label: t('Start {run}', { run: lowerRunName(unit, cycle + 1) }),
      onSelect: () => setAsked('next'),
    },
    ...(mayRestart
      ? [
          {
            label: t('Restart {run}', { run: lowerRunName(unit, cycle) }),
            danger: true,
            disabled: logged === 0,
            onSelect: () => setAsked('restart'),
          },
        ]
      : []),
    { label: t('Stop following it'), ruled: true, onSelect: () => writes.stop.mutate(programId) },
  ];
  return (
    <>
      <button
        type="button"
        className="btn btn-secondary btn-sm"
        disabled={writes.pause.isPending}
        onClick={() => writes.pause.mutate({ programId, paused: !waits })}
      >
        {waits ? <Play size={14} /> : <Pause size={14} />}{' '}
        {run.paused_at !== null ? t('Resume') : waits ? t('Start now') : t('Pause')}
      </button>
      <Menu
        label={t('More for this program')}
        items={items}
        note={
          mayRestart && logged === 0 ? t('Nothing is logged in it yet to start over.') : undefined
        }
      />
      <Question
        {...{ asked, writes, programId, cycle, unit, logged }}
        onClose={() => setAsked(null)}
      />
    </>
  );
}
