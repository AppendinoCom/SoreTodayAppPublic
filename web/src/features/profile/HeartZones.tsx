import { HeartPulse } from 'lucide-react';
import { useState } from 'react';
import { bpmLabel } from '../../cardio/labels';
import { zonesTyped, zoneTexts, type ZoneTexts } from '../../cardio/settings';
import type { CardioSettings } from '../../cardio/types';
import { ZONES, zoneColor } from '../../cardio/zones';
import { ChoiceRow, SettingsGroup } from '../../ui/SettingsKit';
import { useAutomaticZones } from '../../wellness/heartZones';
import { t, tc } from '../../text/text';

type Bounds = CardioSettings['heart_zones'];

const AUTOMATIC = t(
  'The phone works them out from your resting heart rate and your maximum. The year of birth and the maximum are under Body.',
);
const OWN = t('The lowest beats per minute of each zone; zone 1 is everything below zone 2.');

function ZoneRow({
  zone,
  text = null,
  range,
  onChange,
  onDone,
}: {
  zone: number;
  /** What was typed as its lowest beats; null for a zone nothing is typed for. */
  text?: string | null;
  range: string;
  onChange?: (text: string) => void;
  onDone?: () => void;
}) {
  return (
    <div className="flex items-center gap-3 px-4 py-2 text-[15px] lg:px-0 lg:text-[13.5px]">
      <span
        className="h-2 w-2 shrink-0 rounded-full"
        style={{ background: zoneColor(zone) }}
        aria-hidden
      />
      <span className="w-16 shrink-0 font-medium">{t('Zone {zone}', { zone })}</span>
      <span className="min-w-0 flex-1 tabular-nums text-mu">{range}</span>
      {text !== null && (
        <label className="flex shrink-0 items-center gap-1.5">
          <span className="text-xs text-mu">{tc('zone', 'from')}</span>
          <input
            className="field w-20 py-1.5 text-right text-sm tabular-nums"
            inputMode="numeric"
            aria-label={t('Zone {zone} from, beats per minute', { zone })}
            value={text}
            placeholder="–"
            onChange={(event) => onChange?.(event.target.value)}
            onBlur={onDone}
            onKeyDown={(event) => {
              if (event.key === 'Enter') event.currentTarget.blur();
            }}
          />
        </label>
      )}
    </div>
  );
}

interface HeartZonesProps {
  bounds: Bounds;
  onSave: (bounds: Bounds) => void;
}

/** The lowest beats of zones 2 to 5, saved once all four fit. */
function OwnZones({ bounds, onSave }: HeartZonesProps) {
  const [texts, setTexts] = useState<ZoneTexts>(() => zoneTexts(bounds));
  const typed = zonesTyped(texts);
  const shown = typed.state === 'ok' ? typed.bounds : null;
  const type = (index: number, text: string) =>
    setTexts(texts.map((old, i) => (i === index ? text : old)) as unknown as ZoneTexts);
  const save = () => {
    if (typed.state === 'ok' && String(typed.bounds) !== String(bounds)) onSave(typed.bounds);
  };
  return (
    <div className="py-1">
      {ZONES.map((zone, i) => (
        <ZoneRow
          key={zone}
          zone={zone}
          text={i === 0 ? null : texts[i - 1]!}
          range={bpmLabel(zone, zone, shown)}
          onChange={(text) => type(i - 1, text)}
          onDone={save}
        />
      ))}
      {typed.state === 'unfinished' && (
        <p className="px-4 py-2 text-xs text-mu lg:px-0">
          {bounds === null
            ? t('Saved when all four are filled in. Until then the zones stay automatic.')
            : t('Saved when all four are filled in. Until then your last zones stay.')}
        </p>
      )}
      {typed.state === 'wrong' && (
        <p role="alert" className="px-4 py-2 text-xs text-rd lg:px-0">
          {typed.message}
        </p>
      )}
    </div>
  );
}

/** The phone's automatic zones, once it has sent them with the numbers of Wellness. */
function PhoneZones() {
  const zones = useAutomaticZones();
  if (zones === undefined) return null;
  if (zones === null)
    return (
      <p className="px-4 py-2 text-xs text-mu lg:px-0">
        {t(
          'Not known here yet. The phone sends them with the numbers of Wellness, once it knows your year of birth or your maximum heart rate.',
        )}
      </p>
    );
  return (
    <div className="py-1" data-testid="automatic-zones">
      {ZONES.map((zone) => (
        <ZoneRow key={zone} zone={zone} range={bpmLabel(zone, zone, zones.lowers)} />
      ))}
      {zones.isRough && (
        <p className="px-4 py-2 text-xs text-mu lg:px-0">
          {t('From your maximum heart rate alone, until the phone knows your resting heart rate.')}
        </p>
      )}
    </div>
  );
}

/** The lifter's own heart-rate zones, or the phone's automatic ones. */
export function HeartZones({ bounds, onSave }: HeartZonesProps) {
  const [own, setOwn] = useState(bounds !== null);
  const pick = (kind: 'automatic' | 'own') => {
    setOwn(kind === 'own');
    if (kind === 'automatic' && bounds !== null) onSave(null);
  };
  return (
    <SettingsGroup label={t('Heart-rate zones')}>
      <ChoiceRow
        icon={HeartPulse}
        tone="rd"
        title={t('Zones')}
        hint={own ? OWN : AUTOMATIC}
        options={[
          { value: 'automatic', label: t('Automatic') },
          { value: 'own', label: t('Your own') },
        ]}
        value={own ? 'own' : 'automatic'}
        onChange={pick}
      />
      {own ? <OwnZones bounds={bounds} onSave={onSave} /> : <PhoneZones />}
    </SettingsGroup>
  );
}
