import { ArrowLeft } from 'lucide-react';
import { Link, useNavigate } from 'react-router-dom';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { IMPORT_PATH } from '../../start/gettingStarted';
import { PageHeader, SectionCard } from '../../ui/States';
import { BackupCard } from './BackupCard';
import { DataRow, DataRows } from './DataRow';
import { DeleteAccountRow } from './DeleteAccountRow';
import { DeleteEverythingRow, DeleteHistoryRow, DeleteWellnessRow } from './DeleteRows';
import { ExportCsvCard } from './ExportCsvCard';
import { t } from '../../text/text';

function ImportCard() {
  const navigate = useNavigate();
  return (
    <SectionCard title={t('Import from another app')}>
      <DataRows>
        <DataRow
          label={t('Workout history')}
          hint={t(
            'From Hevy, Strong, FitNotes, Fitbod, the old SoreToday app or a Sore Today CSV. You see what comes in first.',
          )}
        >
          <button type="button" className="btn btn-secondary" onClick={() => navigate(IMPORT_PATH)}>
            {t('Import')}
          </button>
        </DataRow>
      </DataRows>
    </SectionCard>
  );
}

/** What comes in from files and goes out into them. */
export function ImportExportSection() {
  const workouts = usePreferences().prefs.focus === 'workouts';
  return (
    <div className="space-y-6">
      {workouts && <ImportCard />}
      <ExportCsvCard />
      <BackupCard />
    </div>
  );
}

/** What can be deleted for good, from the least to the account itself. */
export function DeleteDataSection() {
  return (
    <SectionCard title={t('Delete for good')}>
      <DataRows>
        <DeleteHistoryRow />
        <DeleteWellnessRow />
        <DeleteEverythingRow />
        <DeleteAccountRow />
      </DataRows>
    </SectionCard>
  );
}

/** What the settings hold about the lifter's data on one page, below `lg`. */
export function DataPage() {
  return (
    <>
      <PageHeader
        title={t('Your data')}
        back={
          <Link to="/profile" className="link inline-flex items-center gap-1 text-sm">
            <ArrowLeft size={14} /> {t('Profile')}
          </Link>
        }
      />
      <div className="space-y-6">
        <ImportExportSection />
        <DeleteDataSection />
      </div>
    </>
  );
}
