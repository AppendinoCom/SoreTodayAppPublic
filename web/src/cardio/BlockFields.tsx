import { Minus, Plus } from 'lucide-react';
import type { ReactNode } from 'react';
import { formatClock } from '../lib/format';
import type { DistanceUnit } from '../prefs/appPrefs';
import { TextCell } from '../ui/TextCell';
import { cn } from '../ui/cn';
import {
  fromMeters,
  parseDistance,
  parseTime,
  stepDistance,
  stepSeconds,
  toMeters,
} from './amounts';
import { withZone, zoneOf } from './blocks';
import { talkLabel, zoneLabel, zoneTarget } from './labels';
import type { CardioCatalogue, CardioPart, CardioSession, PartKind } from './types';
import { t } from '../text/text';

type Range = { min: number; max: number };

/** What the fields of a block need besides the block. */
export interface BuilderContext {
  limits: CardioCatalogue['builder'];
  unit: DistanceUnit;
  /** The lifter's own heart-rate zones, to say a target in beats. */
  bounds: readonly number[] | null;
  allowDistance: boolean;
}

const inside = (value: number | null, { min, max }: Range): boolean =>
  value !== null && value >= min && value <= max;

/** A value with a button on either side; it can be typed too. */
export function AmountCell({
  value,
  label,
  less,
  more,
  isValid,
  onCommit,
  onLess,
  onMore,
  disabled = {},
  width = 'w-16',
}: {
  value: string;
  label: string;
  less: string;
  more: string;
  isValid: (text: string) => boolean;
  onCommit: (text: string) => void;
  onLess: () => void;
  onMore: () => void;
  disabled?: { less?: boolean; more?: boolean };
  width?: string;
}) {
  const button = (name: string, icon: ReactNode, onClick: () => void, off = false) => (
    <button
      type="button"
      className="btn btn-ghost p-1.5 max-lg:p-2.5"
      aria-label={name}
      title={name}
      disabled={off}
      onClick={onClick}
    >
      {icon}
    </button>
  );
  return (
    <span className="inline-flex items-center">
      {button(less, <Minus size={13} />, onLess, disabled.less)}
      <TextCell
        boxed
        value={value}
        label={label}
        inputMode="text"
        isValid={isValid}
        onCommit={onCommit}
        className={cn('text-center tabular-nums', width)}
      />
      {button(more, <Plus size={13} />, onMore, disabled.more)}
    </span>
  );
}

export function TimeCell({
  seconds,
  kind,
  range,
  onChange,
}: {
  seconds: number;
  /** What the part is, for the names of its fields. */
  kind: PartKind;
  range: Range;
  onChange: (seconds: number) => void;
}) {
  return (
    <AmountCell
      value={formatClock(seconds)}
      label={t(
        'Time of {part, select, warmup{the warm-up} work{the work} recovery{the rest} cooldown{the cool-down} other{the steady}}',
        { part: kind },
      )}
      less={t(
        'Shorter {part, select, warmup{the warm-up} work{the work} recovery{the rest} cooldown{the cool-down} other{the steady}}',
        { part: kind },
      )}
      more={t(
        'Longer {part, select, warmup{the warm-up} work{the work} recovery{the rest} cooldown{the cool-down} other{the steady}}',
        { part: kind },
      )}
      isValid={(text) => inside(parseTime(text), range)}
      onCommit={(text) => onChange(parseTime(text)!)}
      onLess={() => onChange(stepSeconds(seconds, false, range))}
      onMore={() => onChange(stepSeconds(seconds, true, range))}
      disabled={{ less: seconds <= range.min, more: seconds >= range.max }}
    />
  );
}

export function DistanceCell({
  meters,
  unit,
  range,
  onChange,
}: {
  meters: number;
  unit: DistanceUnit;
  range: Range;
  onChange: (meters: number) => void;
}) {
  const shown = fromMeters(meters, unit);
  return (
    <AmountCell
      value={`${shown} ${unit}`}
      label={t('Distance of the steady part')}
      less={t('Shorter steady part')}
      more={t('Longer steady part')}
      width="w-20"
      isValid={(text) => inside(parseDistance(text), range)}
      onCommit={(text) => onChange(toMeters(parseDistance(text)!, unit))}
      onLess={() => onChange(toMeters(stepDistance(shown, false, range), unit))}
      onMore={() => onChange(toMeters(stepDistance(shown, true, range), unit))}
      disabled={{ less: shown <= range.min, more: shown >= range.max }}
    />
  );
}

/** The heart-rate zone a part aims at: in beats too by the lifter's own zones, else in words. */
export function ZoneCell({
  part,
  kind,
  read,
  context,
  onChange,
}: {
  part: CardioPart;
  /** What the part is, for the names of its fields. */
  kind: PartKind;
  read: CardioSession['parts'][number] | undefined;
  context: BuilderContext;
  onChange: (part: CardioPart) => void;
}) {
  const { zones } = context.limits;
  const now = zoneOf(part, zones, read);
  const key = (zone: { from: number; to: number }) => `${zone.from}-${zone.to}`;
  const { bounds } = context;
  // The words are too long for the field: they stand under it.
  const text = ({ from, to }: { from: number; to: number }) =>
    bounds === null ? zoneLabel(from, to) : zoneTarget(from, to, bounds);
  const known = zones.some((zone) => key(zone) === key(now));
  return (
    <>
      <select
        className={cn('cell-field cell-field-boxed cell-select', bounds !== null && 'zone-beats')}
        aria-label={t(
          'Target of {part, select, warmup{the warm-up} work{the work} recovery{the rest} cooldown{the cool-down} other{the steady}}',
          { part: kind },
        )}
        value={key(now)}
        onChange={(event) => {
          const picked = zones.find((zone) => key(zone) === event.target.value);
          if (picked) onChange(withZone(part, picked));
        }}
      >
        {!known && <option value={key(now)}>{text(now)}</option>}
        {zones.map((zone) => (
          <option key={key(zone)} value={key(zone)}>
            {text(zone)}
          </option>
        ))}
      </select>
      {bounds === null && (
        <span className="block px-1.5 pt-0.5 text-xs text-mu">{talkLabel(now.to)}</span>
      )}
    </>
  );
}
