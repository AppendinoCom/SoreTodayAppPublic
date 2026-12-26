import { useQueryClient } from '@tanstack/react-query';
import { Download, Upload } from 'lucide-react';
import { useRef, useState } from 'react';
import { useAuth } from '../../auth/AuthProvider';
import { downloadBlob } from '../../lib/download';
import { todayString } from '../../lib/format';
import { useNotice } from '../../ui/Notice';
import { SectionCard } from '../../ui/States';
import { isOldAppExport } from './oldAppText';
import { t } from '../../text/text';

interface BackupImportResult {
  imported_rows: number;
  unchanged_rows: number;
}

function useBackupActions() {
  const { api } = useAuth();
  const notice = useNotice();
  const queryClient = useQueryClient();
  const [busy, setBusy] = useState<'download' | 'import' | null>(null);
  const download = async () => {
    setBusy('download');
    try {
      const { blob, filename } = await api.download('/v1/backup');
      downloadBlob(filename ?? `soretoday-backup-${todayString()}.json`, blob);
      notice.show(t('Backup downloaded'));
    } catch (error) {
      notice.error(error);
    } finally {
      setBusy(null);
    }
  };
  const importFile = async (file: File) => {
    setBusy('import');
    try {
      let parsed: unknown;
      try {
        parsed = JSON.parse(await file.text());
      } catch {
        throw new Error(t('This file is not valid JSON'));
      }
      if (isOldAppExport(parsed))
        throw new Error(
          t(
            'This is an export of the old SoreToday app. Take it in under “Import from another app”.',
          ),
        );
      const result = await api.post<BackupImportResult>('/v1/backup', parsed);
      notice.show(
        t(
          'Backup imported: {imported, plural, one{{imported} new row} other{{imported} new rows}}, {unchanged, plural, other{{unchanged} unchanged}}',
          { imported: result.imported_rows, unchanged: result.unchanged_rows },
        ),
      );
      await queryClient.invalidateQueries();
    } catch (error) {
      notice.error(error);
    } finally {
      setBusy(null);
    }
  };
  return { busy, download, importFile };
}

/** Everything the server holds in one file, and the way back in. */
export function BackupCard() {
  const actions = useBackupActions();
  const fileRef = useRef<HTMLInputElement>(null);
  return (
    <SectionCard
      title={t('Backup')}
      description={t(
        'Everything in your account in one file, which the app reads too. It includes health data, so keep the file private.',
      )}
    >
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          className="btn btn-secondary"
          disabled={actions.busy !== null}
          onClick={() => void actions.download()}
        >
          <Download size={15} />{' '}
          {actions.busy === 'download' ? t('Preparing backup…') : t('Download backup')}
        </button>
        <input
          ref={fileRef}
          type="file"
          accept="application/json,.json"
          className="hidden"
          onChange={(event) => {
            const file = event.target.files?.[0];
            event.target.value = '';
            if (file) void actions.importFile(file);
          }}
        />
        <button
          type="button"
          className="btn btn-secondary"
          disabled={actions.busy !== null}
          onClick={() => fileRef.current?.click()}
        >
          <Upload size={15} /> {actions.busy === 'import' ? t('Importing…') : t('Import backup')}
        </button>
      </div>
      <p className="mt-3 text-xs text-mu">
        {t(
          'Import takes a backup made here or in the phone app. If your account has newer changes than the backup, nothing is imported, so nothing gets overwritten.',
        )}
      </p>
    </SectionCard>
  );
}
