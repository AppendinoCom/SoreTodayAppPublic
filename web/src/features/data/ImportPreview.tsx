import { Info } from 'lucide-react';
import { formatNumber } from '../../lib/format';
import { NoticeLine } from '../../ui/NoticeLine';
import { Section } from '../../ui/Section';
import { Segmented } from '../../ui/Segmented';
import { Toggle } from '../../ui/SettingsKit';
import { Facts } from './Facts';
import { ImportNames } from './ImportNames';
import {
  datesText,
  exerciseCounts,
  knownText,
  ownText,
  skippedText,
  walksText,
} from './importText';
import type { HistoryImport, OpenFile } from './useHistoryImport';
import { t } from '../../text/text';

const UNITS = [
  { value: 'kg', label: 'kg' },
  { value: 'lb', label: 'lb' },
] as const;

/** kg or lb, for a file that does not say. */
function UnitChoice({ open, setUnit }: { open: OpenFile; setUnit: HistoryImport['setUnit'] }) {
  return (
    <Section title={t('Weight unit')}>
      <div className="flex flex-wrap items-center gap-x-8 gap-y-2.5 py-2.5">
        <p className="min-w-0 flex-1 basis-64 text-[13px] text-mu">
          {t(
            'The file does not say which unit its weights are in. Pick the one they were logged in.',
          )}
        </p>
        <Segmented
          options={UNITS}
          value={open.unit}
          onChange={(unit) => !open.isSaving && setUnit(unit)}
          className="w-40 lg:w-auto"
        />
      </div>
    </Section>
  );
}

/** Whether workouts that are nothing but a walk come in too, for a file that has some. */
function WalksChoice({
  open,
  setIncludeWalks,
}: { open: OpenFile } & Pick<HistoryImport, 'setIncludeWalks'>) {
  return (
    <Section title={t('Walks')}>
      <div className="flex items-center gap-x-8 py-2.5">
        <div className="min-w-0 flex-1">
          <p className="text-[15px] font-medium lg:text-[13.5px]">{t('Include walks')}</p>
          <p className="mt-0.5 text-[13px] text-mu">{walksText(open.preview.walk_workouts)}</p>
        </div>
        <Toggle
          label={t('Include walks')}
          checked={open.includeWalks}
          disabled={open.isSaving}
          onChange={(include) => void setIncludeWalks(include)}
        />
      </div>
    </Section>
  );
}

/** What a file brings, before anything is saved. */
export function ImportPreview({
  open,
  pick,
  setUnit,
  setIncludeWalks,
}: Pick<HistoryImport, 'pick' | 'setUnit' | 'setIncludeWalks'> & { open: OpenFile }) {
  const { app, preview, picks } = open;
  const exercises = exerciseCounts(preview.names, picks);
  const count = (value: number) => formatNumber(value, 0);
  const notes = [ownText(preview), skippedText(preview.skipped_rows)].filter(
    (note) => note !== null,
  );
  const dates = datesText(preview);
  return (
    <div className="space-y-7">
      <Section title={t('What comes in')} meta={open.file.name}>
        <p className="border-b border-divider py-2.5 text-[13px] text-mu lg:border-line">
          {t(
            'Nothing is saved yet. Check what comes in, then import. The workouts come in outside any program, under their names in {app}.',
            { app: app.name },
          )}
        </p>
        <Facts
          facts={[
            {
              label: t('Workouts'),
              value: count(preview.new_workouts + preview.known_workouts),
              note: knownText(preview),
            },
            { label: t('Sets'), value: count(preview.set_count) },
            ...(dates ? [{ label: t('Dates'), value: dates }] : []),
            { label: t('Exercises found'), value: count(exercises.known) },
            { label: t('New exercises of your own'), value: count(exercises.created) },
            ...(preview.note_count > 0
              ? [{ label: t('Notes'), value: count(preview.note_count) }]
              : []),
          ]}
        />
        {notes.map((note) => (
          <NoticeLine key={note} icon={Info} className="pt-2.5 text-[13px]">
            {note}
          </NoticeLine>
        ))}
      </Section>
      {!preview.is_unit_stated && <UnitChoice open={open} setUnit={setUnit} />}
      {preview.walk_workouts > 0 && <WalksChoice open={open} setIncludeWalks={setIncludeWalks} />}
      <ImportNames open={open} pick={pick} />
    </div>
  );
}
