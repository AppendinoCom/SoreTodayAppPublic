import { AlertTriangle } from 'lucide-react';
import { useRef } from 'react';
import { NoticeLine } from '../../ui/NoticeLine';
import { Spinner } from '../../ui/States';
import { SOURCE_APPS, type SourceApp } from './importText';
import type { HistoryImport, ImportStage } from './useHistoryImport';
import { t } from '../../text/text';

function SourceRow({
  app,
  reading,
  busy,
  onFile,
}: {
  app: SourceApp;
  reading: boolean;
  busy: boolean;
  onFile: (file: File) => void;
}) {
  const input = useRef<HTMLInputElement>(null);
  return (
    <li className="flex flex-wrap items-center gap-x-8 gap-y-2.5 border-b border-divider py-3.5 last:border-b-0 lg:flex-nowrap lg:border-line">
      <div className="min-w-0 flex-1 basis-64">
        <p className="text-[15px] font-medium lg:text-[13.5px]">{app.name}</p>
        <p className="mt-0.5 text-[13px] text-mu">{app.how}</p>
      </div>
      <input
        ref={input}
        type="file"
        accept={app.format === 'oldApp' ? '.json,application/json' : '.csv,text/csv'}
        className="hidden"
        aria-label={t('{app} export file', { app: app.name })}
        onChange={(event) => {
          const file = event.target.files?.[0];
          event.target.value = '';
          if (file) onFile(file);
        }}
      />
      <button
        type="button"
        className="btn btn-secondary shrink-0"
        disabled={busy}
        aria-label={t('Choose a file from {app}', { app: app.name })}
        onClick={() => input.current?.click()}
      >
        {reading ? (
          <>
            <Spinner className="h-4 w-4" /> {t('Reading…')}
          </>
        ) : (
          t('Choose file')
        )}
      </button>
    </li>
  );
}

function Rejected({
  rejected: { app, file, why },
  onReadAs,
}: {
  rejected: NonNullable<Extract<ImportStage, { at: 'choose' }>['rejected']>;
  onReadAs: (app: SourceApp, file: File) => void;
}) {
  const { other } = why;
  return (
    <div role="alert">
      <NoticeLine
        icon={AlertTriangle}
        tone="bad"
        ruled
        className="mb-1"
        actions={
          other && (
            <button
              type="button"
              className="btn btn-secondary"
              onClick={() => onReadAs(other, file)}
            >
              {t('Import it from {app}', { app: other.name })}
            </button>
          )
        }
      >
        <p className="font-medium">
          {t("{file} can't be imported from {app}", { file: file.name, app: app.name })}
        </p>
        <p className="mt-0.5 text-mu">{why.text}</p>
      </NoticeLine>
    </div>
  );
}

/** The apps a history can come from, each with how to export it there and the way to its file. */
export function ImportSources({ stage, open }: Pick<HistoryImport, 'stage' | 'open'>) {
  const reading = stage.at === 'reading' ? stage : null;
  return (
    <>
      {stage.at === 'choose' && stage.rejected && (
        <Rejected rejected={stage.rejected} onReadAs={(app, file) => void open(app, file)} />
      )}
      <ul>
        {SOURCE_APPS.map((app) => (
          <SourceRow
            key={app.format}
            app={app}
            reading={reading?.app === app}
            busy={reading !== null}
            onFile={(file) => void open(app, file)}
          />
        ))}
      </ul>
    </>
  );
}
