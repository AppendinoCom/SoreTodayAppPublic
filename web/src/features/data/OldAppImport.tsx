import { Info } from 'lucide-react';
import type { ReactNode } from 'react';
import type { OldAppImportResult } from '../../api/types';
import { formatNumber } from '../../lib/format';
import { NoticeLine } from '../../ui/NoticeLine';
import { Section } from '../../ui/Section';
import { Facts } from './Facts';
import { datesText, knownText } from './importText';
import type { OpenOldApp } from './useHistoryImport';
import { t } from '../../text/text';

const count = (value: number) => formatNumber(value, 0);
/** A line only for what there is some of. */
const some = (label: string, value: number, note?: string) =>
  value > 0 ? [{ label, value: count(value), note }] : [];

const skippedText = (skipped: number) =>
  t(
    '{skipped, plural, one{{skipped} set or note has no date and stays out.} other{{skipped} sets or notes have no date and stay out.}}',
    { skipped },
  );

/** What an export of the old SoreToday app brings, before anything is saved. */
export function OldAppPreview({ open: { file, preview } }: { open: OpenOldApp }) {
  const dates = datesText(preview);
  const lines = [
    ...(preview.skipped > 0 ? [skippedText(preview.skipped)] : []),
    ...preview.warnings,
  ];
  return (
    <Section title={t('What comes in')} meta={file.name}>
      <p className="border-b border-divider py-2.5 text-[13px] text-mu lg:border-line">
        {t(
          'Nothing is saved yet. Check what comes in, then import. {program} becomes the program you follow, in cycle {cycle}.',
          { program: preview.program_name, cycle: preview.cycle },
        )}
      </p>
      <Facts
        facts={[
          {
            label: t('Program'),
            value: preview.program_name,
            note: preview.is_known_program
              ? t('You have this program. The one in the file takes its place.')
              : null,
          },
          ...some(t('Swapped exercises'), preview.swap_count),
          {
            label: t('Workouts'),
            value: count(preview.new_workouts + preview.known_workouts),
            note: knownText(preview),
          },
          { label: t('Sets'), value: count(preview.set_count) },
          ...(dates ? [{ label: t('Dates'), value: dates }] : []),
          ...some(t('New exercises'), preview.new_exercises),
          ...some(t('Notes'), preview.note_count),
          ...some(
            t('Settings'),
            preview.setting_count,
            t('Units, rest timer and plates, as you had them there.'),
          ),
        ]}
      />
      {lines.map((line, index) => (
        <NoticeLine key={index} icon={Info} className="pt-2.5 text-[13px]">
          {line}
        </NoticeLine>
      ))}
    </Section>
  );
}

export function OldAppDone({
  result,
  actions,
}: {
  result: OldAppImportResult;
  actions: ReactNode;
}) {
  return (
    <Section title={t('Import finished')}>
      <p className="border-b border-divider py-2.5 text-body-sm lg:border-line" role="status">
        {t('{program} is now the program you follow.', { program: result.program_name })}
      </p>
      <Facts
        facts={[
          { label: t('New workouts'), value: count(result.added_workouts) },
          ...some(t('Already here, updated'), result.updated_workouts),
          { label: t('Sets'), value: count(result.set_count) },
          { label: t('New exercises'), value: count(result.created_exercises) },
          { label: t('Notes'), value: count(result.note_count) },
        ]}
      />
      <div className="mt-4 flex flex-wrap gap-2">{actions}</div>
    </Section>
  );
}
