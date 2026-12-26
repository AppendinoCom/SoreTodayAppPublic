import { useState, type FormEvent } from 'react';
import { useQuery } from '@tanstack/react-query';
import type { Program, ProgramRunView } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useClientPrograms } from './useCoachOverview';
import { runName } from '../editor/planUnit';
import { formatDay, todayString } from '../lib/format';
import { RunControls } from '../programs/RunControls';
import { usePlanUnit } from '../programs/useProgramDocuments';
import { OWN_RUNS_KEY, useRunWrites, type RunWrites } from '../programs/useRunWrites';
import { CheckLabel } from '../ui/CheckLabel';
import { SelectField, TextField } from '../ui/Fields';
import { ErrorState, SectionCard, Spinner } from '../ui/States';
import { Status } from '../ui/Status';
import { t, tc } from '../text/text';

/** The lifter's own programs and runs. */
function useOwnPrograms(enabled: boolean) {
  const { api } = useAuth();
  return useQuery({
    queryKey: OWN_RUNS_KEY,
    enabled,
    queryFn: async () => {
      const [programs, runs] = await Promise.all([
        api.get<{ programs: Program[] }>('/v1/programs'),
        api.get<{ runs: ProgramRunView[] }>('/v1/program-runs'),
      ]);
      return { programs: programs.programs, runs: runs.runs };
    },
  });
}

function ActiveRun({
  run,
  writes,
  isOwn,
}: {
  run: ProgramRunView;
  writes: RunWrites;
  isOwn: boolean;
}) {
  const paused = run.paused_at !== null;
  const unit = usePlanUnit(isOwn ? run.program_id : null);
  const startsLater = run.started_at.slice(0, 10) > todayString();
  return (
    <div className="well flex flex-wrap items-center gap-3">
      <span className="min-w-0 grow basis-full sm:basis-0 lg:basis-full">
        <span className="block truncate font-semibold">{run.program_name}</span>
        <span className="block text-xs text-mu">
          {t(startsLater ? '{run} · starts {day}' : '{run} · started {day}', {
            run: runName(unit, run.cycle),
            day: formatDay(run.started_at.slice(0, 10)),
          })}
        </span>
        {paused && <Status tone="warn">{t('Paused')}</Status>}
      </span>
      <RunControls run={run} writes={writes} isOwn={isOwn} />
    </div>
  );
}

interface StartFormProps {
  /** The programs that can be started: all but the one followed. */
  programs: { id: string; name: string }[];
  runs: ProgramRunView[];
  isSwitching: boolean;
  writes: RunWrites;
  isOwn: boolean;
}

/** Starts a program on a day, or goes on with one where its run was left. */
function StartForm({ programs, runs, isSwitching, writes, isOwn }: StartFormProps) {
  const [programId, setProgramId] = useState('');
  const [startDay, setStartDay] = useState(todayString());
  const [restart, setRestart] = useState(false);
  const chosen = (programs.find((p) => p.id === programId) ?? programs[0])?.id ?? '';
  const earlier = runs.find((run) => run.program_id === chosen);
  const goesOn = earlier !== undefined && !restart;
  const unit = usePlanUnit(isOwn ? chosen : null);
  const submit = (event: FormEvent) => {
    event.preventDefault();
    if (!chosen) return;
    const input = { program_id: chosen, ...(!goesOn && { start_day: startDay, restart }) };
    writes.start.mutate(input, { onSuccess: () => setRestart(false) });
  };
  return (
    <form onSubmit={submit} className="grid gap-3">
      <SelectField
        label={isSwitching ? t('Switch to') : t('Start')}
        value={chosen}
        onChange={(event) => setProgramId(event.target.value)}
        options={programs.map((p) => ({ value: p.id, label: p.name }))}
      />
      {earlier && (
        <CheckLabel checked={restart} onChange={setRestart}>
          {unit === 'Cycle'
            ? t('Start a new run instead of going on')
            : t('Start a new cycle instead of going on')}
        </CheckLabel>
      )}
      {!goesOn && (
        <TextField
          label={tc('date', 'On')}
          type="date"
          value={startDay}
          onChange={(event) => setStartDay(event.target.value)}
        />
      )}
      <div>
        <button
          type="submit"
          className="btn btn-secondary btn-sm"
          disabled={!chosen || (!goesOn && !startDay) || writes.start.isPending}
        >
          {writes.start.isPending ? t('Starting…') : isSwitching ? t('Switch') : t('Start program')}
        </button>
      </div>
    </form>
  );
}

/**
 * The program followed, paused or not, and starting or switching one: a client's for their coach
 * (`clientId`), or the lifter's own without one.
 */
export function ProgramRunCard({ clientId = null }: { clientId?: string | null }) {
  const isOwn = clientId === null;
  const own = useOwnPrograms(isOwn);
  const client = useClientPrograms(clientId ?? '', !isOwn);
  const data = isOwn ? own : client;
  const writes = useRunWrites(clientId);
  if (data.isPending)
    return (
      <SectionCard title={t('Program')}>
        <Spinner />
      </SectionCard>
    );
  if (data.isError) return <ErrorState error={data.error} onRetry={() => void data.refetch()} />;
  const { programs, runs } = data.data;
  const active = runs.find((run) => run.is_active) ?? null;
  const others = programs.filter(({ id }) => id !== active?.program_id);
  return (
    <SectionCard title={t('Program')}>
      <div className="space-y-4">
        {active ? (
          <ActiveRun run={active} writes={writes} isOwn={isOwn} />
        ) : (
          <p className="text-sm text-mu">
            {isOwn ? t('You follow no program.') : t('Follows no program.')}
          </p>
        )}
        {programs.length === 0 && (
          <p className="text-sm text-mu">
            {isOwn
              ? t('Make or import a program below to follow it.')
              : t('The client has no programs. Give them one from the overview.')}
          </p>
        )}
        {others.length > 0 && (
          <StartForm {...{ runs, writes, isOwn }} programs={others} isSwitching={active !== null} />
        )}
      </div>
    </SectionCard>
  );
}
