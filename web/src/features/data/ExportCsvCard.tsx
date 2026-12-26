import { useState } from 'react';
import { useAuth } from '../../auth/AuthProvider';
import { downloadBlob } from '../../lib/download';
import { useNotice } from '../../ui/Notice';
import { SectionCard, Spinner } from '../../ui/States';
import { DataRow, DataRows } from './DataRow';
import { t } from '../../text/text';

const FILES = [
  { id: 'workouts', label: t('Workouts'), name: 'workouts.csv', hint: t('One row per logged set') },
  {
    id: 'body-weight',
    label: t('Body weight'),
    name: 'body_weight.csv',
    hint: t('One row per weigh-in'),
  },
  {
    id: 'measurements',
    label: t('Measurements'),
    name: 'measurements.csv',
    hint: t('One row per body measurement'),
  },
  {
    id: 'wellness',
    label: t('Wellness'),
    name: 'wellness.csv',
    hint: t('One row per day. It holds your health data: sleep, heart, check-ins and Readiness'),
  },
] as const;
type CsvFile = (typeof FILES)[number];

function useCsvDownload() {
  const { api } = useAuth();
  const notice = useNotice();
  const [busy, setBusy] = useState<CsvFile['id'] | null>(null);
  const download = async ({ id, name }: CsvFile) => {
    setBusy(id);
    try {
      const zone = Intl.DateTimeFormat().resolvedOptions().timeZone;
      const { blob } = await api.download(
        `/v1/csv-export/${id}?time_zone=${encodeURIComponent(zone)}`,
      );
      // A file without a row comes as no content at all.
      if (blob.size === 0) notice.show(t('Nothing to export yet'), 'info');
      else downloadBlob(name, blob);
    } catch (error) {
      notice.error(error);
    } finally {
      setBusy(null);
    }
  };
  return { busy, download };
}

/** The log as spreadsheet files; the workouts one can be imported back. */
export function ExportCsvCard() {
  const { busy, download } = useCsvDownload();
  return (
    <SectionCard
      title={t('Export CSV')}
      description={t('For a spreadsheet, or to bring your workouts into another account')}
    >
      <DataRows>
        {FILES.map((file) => (
          <DataRow key={file.id} label={file.label} hint={file.hint}>
            <button
              type="button"
              className="btn btn-secondary"
              disabled={busy !== null}
              aria-label={t('Download {name}', { name: file.name })}
              onClick={() => void download(file)}
            >
              {busy === file.id && <Spinner className="h-4 w-4" />} {t('Download')}
            </button>
          </DataRow>
        ))}
      </DataRows>
    </SectionCard>
  );
}
