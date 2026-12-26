import { useQuery } from '@tanstack/react-query';
import { RefreshCw } from 'lucide-react';
import { useState } from 'react';
import type { CollectionName, SyncOverview } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { withheldText } from '../../instance/capabilityText';
import { isWithheld, useCapabilities } from '../../instance/useInstance';
import { formatNumber, formatUpdated } from '../../lib/format';
import { ErrorState, SectionCard, Spinner } from '../../ui/States';
import { t } from '../../text/text';

const LABELS: Record<CollectionName, string> = {
  exercises: t('Exercises'),
  gyms: t('Gyms'),
  settings: t('Settings'),
  programs: t('Programs'),
  program_runs: t('Program runs'),
  slot_changes: t('Plan swaps'),
  routine_folders: t('Routine folders'),
  routines: t('Routines'),
  workouts: t('Workouts'),
  workout_exercises: t('Workout exercises'),
  logged_sets: t('Logged sets'),
  exercise_notes: t('Exercise notes'),
  progress_resets: t('Progress resets'),
  week_plan_days: t('Week plan days'),
  day_moves: t('Day moves'),
  planned_sessions: t('Planned sessions'),
  day_notes: t('Coach day notes'),
  body_weights: t('Weigh-ins'),
  body_measurements: t('Body measurements'),
  wellness_days: t('Wellness days'),
  wellness_check_ins: t('Wellness check-ins'),
};

function Summary({ overview }: { overview: SyncOverview }) {
  const total = overview.collections.reduce((sum, entry) => sum + entry.rows, 0);
  const used = overview.collections.filter((entry) => entry.rows > 0).length;
  const figures = [
    [t('Live rows'), total],
    [t('Change cursor'), overview.cursor],
    [t('Collections with data'), used],
  ] as const;
  return (
    <dl className="mb-4 grid grid-cols-2 gap-2 sm:grid-cols-3">
      {figures.map(([label, value]) => (
        <div key={label} className="tile">
          <dt className="text-xs text-mu">{label}</dt>
          <dd className="mt-0.5 text-figure tabular-nums">{formatNumber(value, 0)}</dd>
        </div>
      ))}
    </dl>
  );
}

function OverviewTable({ overview, showEmpty }: { overview: SyncOverview; showEmpty: boolean }) {
  const visible = overview.collections.filter((entry) => showEmpty || entry.rows > 0);
  return (
    <div className="overflow-x-auto">
      <table className="w-full text-left text-sm">
        <thead>
          <tr className="border-b border-divider text-xs text-mu">
            <th className="py-2 font-medium">{t('Collection')}</th>
            <th className="py-2 text-right font-medium">{t('Live rows')}</th>
            <th className="hidden py-2 pl-4 font-medium sm:table-cell">{t('Last write')}</th>
          </tr>
        </thead>
        <tbody className="divide-y divide-divider">
          {visible.map((entry) => (
            <tr key={entry.collection}>
              <td className="py-2.5">
                {LABELS[entry.collection]}
                <span className="ml-2 hidden font-mono text-[11px] text-li sm:inline">
                  {entry.collection}
                </span>
              </td>
              <td className="py-2.5 text-right tabular-nums text-xs">{entry.rows}</td>
              <td className="hidden py-2.5 pl-4 text-xs text-mu sm:table-cell">
                {formatUpdated(entry.last_updated_at)}
              </td>
            </tr>
          ))}
          {visible.length === 0 && (
            <tr>
              <td colSpan={3} className="py-6 text-center text-sm text-mu">
                {t(
                  'No live rows on the server yet. Sign in from the app and sync to fill this in.',
                )}
              </td>
            </tr>
          )}
        </tbody>
      </table>
    </div>
  );
}

export function OverviewCard() {
  const { api } = useAuth();
  const [showEmpty, setShowEmpty] = useState(false);
  const capabilities = useCapabilities();
  const noSync = isWithheld(capabilities.data, 'sync');
  const query = useQuery({
    queryKey: ['sync-overview'],
    queryFn: () => api.get<SyncOverview>('/v1/sync/overview'),
    enabled: !noSync,
  });
  if (noSync) {
    return (
      <SectionCard title={t('Sync overview')}>
        <p className="text-sm text-mu">{withheldText('sync')}</p>
      </SectionCard>
    );
  }
  if (query.isPending) {
    return (
      <SectionCard title={t('Sync overview')}>
        <div className="flex items-center gap-2 text-sm text-mu">
          <Spinner /> {t('Reading server data…')}
        </div>
      </SectionCard>
    );
  }
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  return (
    <SectionCard
      title={t('Sync overview')}
      description={t(
        'What the server currently holds for your account. Deleted rows stay as markers for other devices and are not counted.',
      )}
      actions={
        <>
          <label className="flex cursor-pointer items-center gap-2 text-xs text-mu">
            <input
              type="checkbox"
              checked={showEmpty}
              onChange={(event) => setShowEmpty(event.target.checked)}
            />
            {t('Show empty collections')}
          </label>
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => void query.refetch()}
          >
            <RefreshCw size={14} /> {t('Refresh')}
          </button>
        </>
      }
    >
      <Summary overview={query.data} />
      <OverviewTable overview={query.data} showEmpty={showEmpty} />
    </SectionCard>
  );
}
