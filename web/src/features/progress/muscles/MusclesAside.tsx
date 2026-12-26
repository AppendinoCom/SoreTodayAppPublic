import { muscleWord } from '../../../catalog/shownWords';
import { Link } from 'react-router-dom';
import type { MuscleRow, MusclesOverTime } from '../../../api/types';
import { aimText } from '../../../figure/aim';
import { neverText, rangeText } from '../../../figure/viewParts';
import { formatDay, formatNumber } from '../../../lib/format';
import { Change } from '../../../stats/Figures';
import { musclePath } from '../../../stats/opens';
import { isComparable } from '../../../stats/period';
import { usePeriod } from '../../../stats/useStats';
import { amountChange, daysAgo, REGION_NAMES } from '../../../stats/words';
import { RangeBar } from '../../../ui/charts/Small';
import { cn } from '../../../ui/cn';
import { Section } from '../../../ui/Section';
import { t, tc } from '../../../text/text';

type Region = MuscleRow['region'];

/** What the bar of a part of the body says when it is pointed at. */
const regionTip = (
  { region, share, sets }: MusclesOverTime['regions'][number],
  change: string | null,
  isPicked: boolean,
) => ({
  title: REGION_NAMES[region],
  rows: [
    {
      name: t('Share of all sets'),
      color: 'var(--ac)',
      value: `${Math.round(share * 100)}%`,
      change,
    },
    { name: t('Sets'), color: '', value: formatNumber(sets) },
  ],
  against: t('the period before'),
  opens: { text: isPicked ? t('Shows the whole body') : t('Shows only these muscles') },
});

function RegionRow({
  entry,
  top,
  compares,
  isPicked,
  isOther,
  onClick,
}: {
  entry: MusclesOverTime['regions'][number];
  top: number;
  compares: boolean;
  isPicked: boolean;
  isOther: boolean;
  onClick: () => void;
}) {
  const { region, share, share_before: before } = entry;
  const change =
    before === null ? null : t('{change} pts', { change: amountChange((share - before) * 100, 0) });
  return (
    <li className="border-b border-line">
      <button
        type="button"
        aria-pressed={isPicked}
        className={cn(
          'grid w-full grid-cols-[4.5rem_minmax(0,1fr)_2.25rem_3.5rem] items-center gap-2.5 py-2 text-left text-sm hover:bg-hover',
          isPicked && 'font-semibold',
          isOther && 'text-mu',
        )}
        onClick={onClick}
      >
        <span>{REGION_NAMES[region]}</span>
        <RangeBar
          value={share}
          before={compares ? before : null}
          top={top}
          tip={regionTip(entry, compares ? change : null, isPicked)}
        />
        <span className="text-right font-medium tabular-nums">{Math.round(share * 100)}%</span>
        <span className="text-right text-xs">
          {before !== null && (
            <Change>
              {compares ? change : t('was {before}%', { before: Math.round(before * 100) })}
            </Change>
          )}
        </span>
      </button>
    </li>
  );
}

/** How the work was split between the parts of the body; a click narrows the page to one. */
export function RegionShares({
  data,
  picked,
  onPick,
}: {
  data: MusclesOverTime;
  picked: Region | null;
  onPick: (region: Region | null) => void;
}) {
  const top = Math.max(...data.regions.map((entry) => entry.share), 0.01);
  return (
    <Section title={tc('share', 'Split')} meta={t('Share of all sets')} className="mt-5">
      <ul>
        {data.regions.map((entry) => (
          <RegionRow
            key={entry.region}
            entry={entry}
            top={top}
            compares={isComparable(data.period)}
            isPicked={entry.region === picked}
            isOther={picked !== null && entry.region !== picked}
            onClick={() => onPick(entry.region === picked ? null : entry.region)}
          />
        ))}
      </ul>
      {picked !== null && (
        <button type="button" className="link mt-2 text-[13px]" onClick={() => onPick(null)}>
          {t('Show the whole body')}
        </button>
      )}
    </Section>
  );
}

/** Two weeks without a set: longer than any muscle needs to recover. */
const LONG_WITHOUT_DAYS = 14;

/** The muscles that wait longest for work. */
export function NotLately({ muscles }: { muscles: readonly MuscleRow[] }) {
  const { link } = usePeriod();
  const waiting = muscles
    .filter((entry) => entry.days_since === null || entry.days_since >= LONG_WITHOUT_DAYS)
    .sort((a, b) => (a.days_since ?? Infinity) - (b.days_since ?? Infinity));
  return (
    <Section title={t('Two weeks or more without a whole set')}>
      {waiting.length === 0 ? (
        <p className="py-2.5 text-sm text-mu">
          {t('None. Every muscle had one in the last two weeks.')}
        </p>
      ) : (
        <ul>
          {waiting.map((entry) => (
            <li key={entry.muscle} className="border-b border-line">
              <Link
                to={link(musclePath(entry.muscle))}
                className="flex items-baseline justify-between gap-3 py-2 text-sm hover:bg-hover"
              >
                <span>{muscleWord(entry.muscle)}</span>
                <span className="text-right tabular-nums text-mu">
                  {entry.last_trained_on
                    ? `${daysAgo(entry.days_since)} · ${formatDay(entry.last_trained_on)}`
                    : neverText(entry)}
                </span>
              </Link>
            </li>
          ))}
        </ul>
      )}
    </Section>
  );
}

/** The app's words on how sets and recovery are worked out. */
export function HowCounted({ data, showLink }: { data: MusclesOverTime; showLink: boolean }) {
  const { aim, muscles } = data;
  const rangeOf = (name: string) =>
    rangeText(muscles.find(({ muscle }) => muscle === name)?.range ?? null) ?? '';
  const [large, small] = [rangeOf('Chest'), rangeOf('Biceps')];
  return (
    <Section title={t('How this is counted')}>
      <div className="space-y-2 pt-2.5 text-[13px] text-mu">
        <p>
          {t(
            'A working set counts as one set for the main muscles of the exercise and as half a set for the muscles that help. Drop sets and other sets that continue the one before count half; warm-ups do not count.',
          )}
        </p>
        <p>
          {t(
            'Range: the sets a week the app asks for with {aim}: {large} for a large muscle, {small} for a small one. Lats and mid back are judged together as the back. A guide, not a verdict.',
            { aim: aimText(aim), large, small },
          )}
          {showLink && !aim.is_goal_set && (
            <>
              {' '}
              <Link to="/profile" className="link">
                {t('Set your goal')}
              </Link>
            </>
          )}
        </p>
        <p>
          {t(
            'Recovery: hard sets tire the muscle an exercise targets fully and its helpers partly. Small muscles recover in about two days, large ones in up to four.',
          )}
        </p>
        <p>
          {t(
            'Progress: estimated one-rep max of the last 4 weeks against the 4 before, without deload and intro weeks.',
          )}
        </p>
      </div>
    </Section>
  );
}
