import { ArrowDown, ArrowUp, GripVertical, Pencil, Plus, Trash2 } from 'lucide-react';
import { useState } from 'react';
import {
  addedBand,
  BAND_STARTERS,
  bandStrength,
  MAX_BANDS,
  movedBand,
  removedBand,
  replacedBand,
  shownBandLabels,
  sortedByStrength,
  withBands,
  type GymBand,
} from '../../../gyms/weights/gymBands';
import type { WeightUnit } from '../../../prefs/appPrefs';
import { cn } from '../../../ui/cn';
import { Swatch } from '../../../ui/Swatch';
import { Menu, type MenuItem } from '../../../ui/Menu';
import { useRowDrag } from '../../../ui/useRowDrag';
import { BandDialog } from './BandDialog';
import type { WeightsProps } from './WeightListEditor';
import { t } from '../../../text/text';

/** Common sets to begin the list from, offered while there is none. */
function Starters({ onStart }: { onStart: (bands: readonly GymBand[]) => void }) {
  return (
    <>
      <p className="text-[13px] text-mu">
        {t('No bands listed. Sets pick from plain colours until you list yours.')}
      </p>
      <p className="label mt-3">{t('Start from a common set')}</p>
      <div className="flex flex-wrap gap-2">
        {BAND_STARTERS.map(({ name, bands }) => (
          <button
            key={name}
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={() => onStart(bands)}
          >
            {name}
          </button>
        ))}
      </div>
    </>
  );
}

function BandRow({
  band,
  label,
  unit,
  grip,
  items,
  onEdit,
}: {
  band: GymBand;
  label: string;
  unit: WeightUnit;
  grip: ReturnType<ReturnType<typeof useRowDrag>['grip']>;
  items: MenuItem[];
  onEdit: () => void;
}) {
  const strength = bandStrength(band, unit);
  return (
    <div className="flex min-h-10 items-center gap-2">
      <span {...grip} className="cursor-grab text-li max-lg:hidden" title={t('Drag to reorder')}>
        <GripVertical size={14} aria-hidden />
      </span>
      <button
        type="button"
        className="flex min-w-0 flex-1 items-center gap-2.5 rounded-[7px] py-1.5 text-left text-[15px] outline-offset-2 hover:underline lg:text-[13.5px]"
        aria-label={t('Edit {label}', { label })}
        onClick={onEdit}
      >
        <Swatch color={band.color} />
        <span className="min-w-0 truncate">{label}</span>
      </button>
      <span className="shrink-0 whitespace-nowrap text-[13px] tabular-nums text-mu">
        {[strength, (band.count ?? 1) > 1 && `×${band.count}`].filter(Boolean).join(' · ')}
      </span>
      <Menu label={t('Options of {label}', { label })} items={items} />
    </div>
  );
}

/** What can be done to the band at `index`. */
function bandMenu(
  bands: readonly GymBand[],
  index: number,
  onChange: (bands: readonly GymBand[]) => void,
  onEdit: (index: number) => void,
): MenuItem[] {
  return [
    { label: t('Edit'), icon: <Pencil size={15} />, onSelect: () => onEdit(index) },
    {
      label: t('Move up'),
      icon: <ArrowUp size={15} />,
      disabled: index === 0,
      onSelect: () => onChange(movedBand(bands, index, index - 1)),
    },
    {
      label: t('Move down'),
      icon: <ArrowDown size={15} />,
      disabled: index === bands.length - 1,
      onSelect: () => onChange(movedBand(bands, index, index + 1)),
    },
    {
      label: t('Remove band'),
      icon: <Trash2 size={15} />,
      danger: true,
      ruled: true,
      onSelect: () => onChange(removedBand(bands, index)),
    },
  ];
}

function BandList({
  bands,
  unit,
  onChange,
  onEdit,
}: {
  bands: readonly GymBand[];
  unit: WeightUnit;
  onChange: (bands: readonly GymBand[]) => void;
  onEdit: (index: number) => void;
}) {
  const drag = useRowDrag((from, to) => onChange(movedBand(bands, from, to)));
  const labels = shownBandLabels(bands);
  return (
    <>
      <p className="text-[13px] text-mu">
        {t('Lightest first: this order is the ladder from easiest to hardest.')}
      </p>
      <ol className="mt-1">
        {bands.map((band, index) => (
          <li
            key={index}
            className={cn(
              'border-b border-divider lg:border-line',
              drag.over === index && 'bg-hover',
            )}
            {...drag.row(index)}
          >
            <BandRow
              band={band}
              label={labels[index]!}
              unit={unit}
              grip={drag.grip(index)}
              items={bandMenu(bands, index, onChange, onEdit)}
              onEdit={() => onEdit(index)}
            />
          </li>
        ))}
      </ol>
    </>
  );
}

/** The bands of a gym, from the easiest to the hardest: the ladder a set picks from. */
export function BandsEditor({ weights, unit, onChange }: WeightsProps) {
  const bands: readonly GymBand[] = weights?.bands ?? [];
  const [editing, setEditing] = useState<number | null>(null);
  const set = (next: readonly GymBand[]) => onChange(withBands(weights, next));
  const edited = editing === null ? undefined : bands[editing];
  const finish = (next: readonly GymBand[]) => {
    set(next);
    setEditing(null);
  };
  const sorted = sortedByStrength(bands);
  return (
    <>
      {bands.length === 0 ? (
        <Starters onStart={set} />
      ) : (
        <BandList bands={bands} unit={unit} onChange={set} onEdit={setEditing} />
      )}
      <div className="mt-2 flex flex-wrap items-center gap-2">
        <button
          type="button"
          className="btn btn-secondary btn-sm"
          disabled={bands.length >= MAX_BANDS}
          onClick={() => {
            set(addedBand(bands));
            setEditing(bands.length);
          }}
        >
          <Plus size={14} /> {t('Add a band')}
        </button>
        {sorted.some((band, index) => band !== bands[index]) && (
          <button type="button" className="btn btn-ghost btn-sm" onClick={() => set(sorted)}>
            {t('Sort by resistance')}
          </button>
        )}
      </div>
      {editing !== null && edited && (
        <BandDialog
          band={edited}
          label={shownBandLabels(bands)[editing]!}
          unit={unit}
          onSave={(band) => finish(replacedBand(bands, editing, band))}
          onRemove={() => finish(removedBand(bands, editing))}
          onClose={() => setEditing(null)}
        />
      )}
    </>
  );
}
