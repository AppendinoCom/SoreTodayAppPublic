import type { ReactNode } from 'react';
import { formatNumber } from '../../lib/format';
import { Section } from '../../ui/Section';
import { Spinner } from '../../ui/States';
import { Facts } from './Facts';
import { ImportPreview } from './ImportPreview';
import { ImportSources } from './ImportSources';
import { OldAppDone, OldAppPreview } from './OldAppImport';
import type { HistoryImport, ImportStage } from './useHistoryImport';
import { t } from '../../text/text';

type At<K extends ImportStage['at']> = Extract<ImportStage, { at: K }>;

/** Import or leave the checked file. */
export function ImportActions({
  open,
  save,
  startOver,
}: Pick<HistoryImport, 'save' | 'startOver'> & { open: At<'preview'> | At<'oldApp'> }) {
  const { preview, isSaving } = open;
  const isRecounting = open.at === 'preview' && open.isRecounting;
  const count = preview.new_workouts + preview.known_workouts;
  // The old app's file brings a program, so there is something to take in even without a log.
  const hasProgram = 'program_name' in preview;
  return (
    <>
      <button
        type="button"
        className="btn btn-ghost max-lg:px-3"
        disabled={isSaving}
        onClick={startOver}
      >
        {/* A phone's bar has no room for the long words next to "Import 1,040 workouts". */}
        <span className="lg:hidden">{t('Other file')}</span>
        <span className="max-lg:hidden">{t('Choose another file')}</span>
      </button>
      <button
        type="button"
        className="btn btn-primary max-lg:flex-1"
        disabled={isSaving || isRecounting || (count === 0 && !hasProgram)}
        onClick={() => void save()}
      >
        {isSaving ? (
          <>
            <Spinner className="h-4 w-4" /> {t('Importing…')}
          </>
        ) : hasProgram ? (
          t('Import everything')
        ) : (
          t('{count, plural, one{Import {count} workout} other{Import {count} workouts}}', {
            count,
          })
        )}
      </button>
    </>
  );
}

function Done({ stage: { app, result }, actions }: { stage: At<'done'>; actions: ReactNode }) {
  const count = (value: number) => formatNumber(value, 0);
  return (
    <Section title={t('Import finished')}>
      <p className="border-b border-divider py-2.5 text-body-sm lg:border-line" role="status">
        {t('Your {app} history is in your log.', { app: app.name })}
      </p>
      <Facts
        facts={[
          { label: t('New workouts'), value: count(result.added_workouts) },
          ...(result.updated_workouts > 0
            ? [{ label: t('Already here, updated'), value: count(result.updated_workouts) }]
            : []),
          { label: t('Sets'), value: count(result.set_count) },
          { label: t('New exercises'), value: count(result.created_exercises) },
          { label: t('Notes'), value: count(result.note_count) },
        ]}
      />
      <div className="mt-4 flex flex-wrap gap-2">{actions}</div>
    </Section>
  );
}

/** Pick a file, check what comes in, see what came. `done`: the ways on once it is in. */
export function ImportFlow({ history, done }: { history: HistoryImport; done: ReactNode }) {
  const { stage } = history;
  if (stage.at === 'preview') return <ImportPreview {...history} open={stage} />;
  if (stage.at === 'oldApp') return <OldAppPreview open={stage} />;
  if (stage.at === 'done') return <Done stage={stage} actions={done} />;
  if (stage.at === 'oldAppDone') return <OldAppDone result={stage.result} actions={done} />;
  return <ImportSources {...history} />;
}
