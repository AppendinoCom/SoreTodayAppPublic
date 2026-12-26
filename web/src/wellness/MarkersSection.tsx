import { Link } from 'react-router-dom';
import type { WellnessDay } from '../api/types';
import { formatMonthDay } from '../lib/format';
import { Section } from '../ui/Section';
import { cn } from '../ui/cn';
import {
  markerAmount,
  markerCaption,
  markerKind,
  markerName,
  MARKERS,
  markersOf,
  type Marker,
  type MarkerValue,
} from './markers';
import { t } from '../text/text';

function MarkerRow({ marker, value }: { marker: Marker; value: MarkerValue }) {
  const kind = markerKind(value);
  const caption = markerCaption(marker, value);
  const isWorse = value.mark === 'worse';
  return (
    <li className="border-b border-line">
      <Link
        to={`/wellness/${marker}`}
        className="flex items-baseline gap-3 py-2 text-sm hover:bg-hover"
      >
        <span className="min-w-0 flex-1">
          {markerName(marker, value)}
          {kind && <span className="ml-1.5 text-xs text-mu">{kind}</span>}
          {caption && <span className="block text-xs text-mu">{caption}</span>}
        </span>
        <span className="shrink-0 text-right">
          <span className={cn('font-semibold tabular-nums', isWorse && 'text-am')}>
            {markerAmount(marker, value.value, value.kind)}
          </span>
          {value.day && <span className="block text-xs text-mu">{formatMonthDay(value.day)}</span>}
        </span>
      </Link>
    </li>
  );
}

/** The day's biomarkers with their 7-day average and normal range; each opens its own page. */
export function MarkersSection({ day }: { day: WellnessDay }) {
  const values = markersOf(day);
  const shown = MARKERS.flatMap((marker) => {
    const value = values[marker];
    return value ? [{ marker, value }] : [];
  });
  if (shown.length === 0) return null;
  return (
    <Section title={t('Biomarkers')}>
      <ul>
        {shown.map(({ marker, value }) => (
          <MarkerRow key={marker} marker={marker} value={value} />
        ))}
      </ul>
    </Section>
  );
}
