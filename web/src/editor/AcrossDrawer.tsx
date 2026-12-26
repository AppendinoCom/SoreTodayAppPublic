import { useEffortShown } from '../prefs/EffortShown';
import { Menu } from '../ui/Menu';
import { Drawer } from '../ui/Overlay';
import { Status } from '../ui/Status';
import { copyToEmpty, weekMenu, type AcrossDay } from './acrossMenu';
import { slotAcrossWeeks, type WeekOfSlot } from './acrossWeeks';
import { usePercentWords } from './PercentLoads';
import { weekName } from './planUnit';
import { weekKindOf } from './program';
import { weekOf } from './programResolve';
import { describeSets } from './sets';
import { t } from '../text/text';

/** The week by its number, with the name of its block and what it is for. */
function WeekHeading({ at, week }: { at: AcrossDay; week: number }) {
  const document = weekOf(at.program, week);
  const kind = weekKindOf(document);
  // A week called just what it is says so once.
  const label = document.label?.trim().replace(/^(deload|intro)( week)?$/i, '');
  return (
    <span className="flex items-center gap-2 text-card-title-sm">
      {weekName(at.unit, week)}
      {label && label !== weekName(at.unit, week) && (
        <span className="min-w-0 truncate font-normal text-mu">{label}</span>
      )}
      {kind !== 'normal' && (
        <Status tone={kind === 'deload' ? 'warn' : 'bl'} className="text-xs font-normal">
          {kind === 'deload' ? t('Deload') : t('Intro')}
        </Status>
      )}
    </span>
  );
}

function WeekRow({
  at,
  row,
  slotId,
  name,
  nameOf,
  onWeek,
}: {
  at: AcrossDay;
  row: WeekOfSlot;
  slotId: string;
  name: string;
  nameOf: (exerciseId: string) => string;
  onWeek: (week: number) => void;
}) {
  const effort = useEffortShown();
  const percent = usePercentWords(nameOf);
  const { slot } = row;
  // A week may do another exercise in its place.
  const other = slot?.exercise ? nameOf(slot.exercise) : name;
  const text = slot
    ? [other !== name && other, describeSets(slot, effort, percent)].filter(Boolean).join(' · ')
    : t('Not in this {unit, select, Cycle{cycle} other{week}}', { unit: at.unit });
  return (
    <li className="flex items-center gap-2 border-b border-divider py-1 last:border-b-0">
      <button
        type="button"
        className="min-w-0 flex-1 rounded-control py-1.5 text-left disabled:cursor-default"
        disabled={slot === null}
        aria-label={t('Edit {unit, select, Cycle{cycle} other{week}} {week}', {
          unit: at.unit,
          week: row.week,
        })}
        onClick={() => onWeek(row.week)}
      >
        <WeekHeading at={at} week={row.week} />
        <span className="block text-secondary text-mu">{text}</span>
      </button>
      <Menu
        label={t('Actions for {name} in {unit, select, Cycle{cycle} other{week}} {week}', {
          name,
          unit: at.unit,
          week: row.week,
        })}
        items={weekMenu(at, slotId, name, row)}
      />
    </li>
  );
}

/** One exercise through every week of the program on a narrow screen; a week opens its sets. */
export function AcrossDrawer({
  at,
  slotId,
  week,
  nameOf,
  onWeek,
  onClose,
}: {
  at: AcrossDay;
  slotId: string;
  /** The week on screen, whose sets the empty ones get. */
  week: number;
  nameOf: (exerciseId: string) => string;
  onWeek: (week: number) => void;
  onClose: () => void;
}) {
  const rows = slotAcrossWeeks(at.program, at.dayId, slotId);
  const shown = (rows.find((row) => row.week === week) ?? rows[0])?.slot ?? null;
  const known = shown ?? rows.find((row) => row.slot !== null)?.slot;
  const name = known?.exercise ? nameOf(known.exercise) : t('The exercise');
  const fill = shown && copyToEmpty(at, { slot: shown, week, name }, rows);
  return (
    <Drawer
      open
      title={t('{name} across {unit, select, Cycle{cycles} other{weeks}}', { name, unit: at.unit })}
      subtitle={t('Each row changes its own {unit, select, Cycle{cycle} other{week}} only.', {
        unit: at.unit,
      })}
      onClose={onClose}
      footer={
        <button type="button" className="btn btn-primary" onClick={onClose}>
          {t('Done')}
        </button>
      }
    >
      {fill && (
        <button type="button" className="btn btn-secondary mb-3" onClick={fill.run}>
          {fill.label}
        </button>
      )}
      <ul>
        {rows.map((row) => (
          <WeekRow key={row.week} {...{ at, row, slotId, name, nameOf, onWeek }} />
        ))}
      </ul>
    </Drawer>
  );
}
