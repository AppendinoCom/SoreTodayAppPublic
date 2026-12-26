import { useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import type { MuscleRow, MusclesOverTime } from '../../../api/types';
import { FigureLegend, MuscleFigure } from '../../../figure/MuscleFigure';
import type { FigureView } from '../../../figure/viewParts';
import { usePickedView } from '../../../figure/useViews';
import { useOpens } from '../../../stats/opens';
import { REGION_NAMES } from '../../../stats/words';
import { SelectField } from '../../../ui/Fields';
import { Segmented } from '../../../ui/Segmented';
import { MuscleTable } from './MuscleTable';
import { RegionShares } from './MusclesAside';
import { t } from '../../../text/text';

type Region = MuscleRow['region'];

/** The part of the body the page is narrowed to, kept in the address. */
function useRegion() {
  const [params, setParams] = useSearchParams();
  const asked = params.get('region');
  const region = asked !== null && asked in REGION_NAMES ? (asked as Region) : null;
  const setRegion = (next: Region | null) =>
    setParams(
      (old) => {
        const changed = new URLSearchParams(old);
        if (next === null) changed.delete('region');
        else changed.set('region', next);
        return changed;
      },
      { replace: true },
    );
  return { region, setRegion };
}

/**
 * The body from both sides and the table of its muscles, one picture of the same thing: what the
 * colours mean is picked over both, and the muscle under the pointer is marked in both.
 */
export function MuscleBoard({ data }: { data: MusclesOverTime }) {
  const { views, view, pick } = usePickedView(data);
  const [sets] = views;
  const { region, setRegion } = useRegion();
  const [pointed, setPointed] = useState<string | null>(null);
  const opens = useOpens();
  if (!view || !sets) return null;
  const muscles =
    region === null ? data.muscles : data.muscles.filter((entry) => entry.region === region);
  return (
    <section aria-label={t('Body')} className="min-w-0">
      <ViewPicker views={views} view={view} onPick={pick} />
      <p className="mt-2.5 text-[13px] text-mu">{view.about}</p>
      <div className="mt-4 grid gap-x-10 gap-y-6 lg:grid-cols-[250px_minmax(0,1fr)] wide:grid-cols-[400px_minmax(0,1fr)]">
        <div className="min-w-0">
          <MuscleFigure
            muscles={data.muscles}
            view={view}
            opensOf={opens.muscle}
            marked={pointed}
            onRead={setPointed}
            isShown={(entry) => region === null || entry.region === region}
            className="mx-auto max-w-[340px] wide:max-w-[400px]"
          />
          <FigureLegend view={view} muscles={muscles} className="mt-3" />
          <RegionShares data={data} picked={region} onPick={setRegion} />
        </div>
        <MuscleTable
          muscles={muscles}
          period={data.period}
          view={view}
          sets={sets}
          pointed={pointed}
          onPoint={setPointed}
        />
      </div>
    </section>
  );
}

/** What the colours mean: words side by side, or one picker where they do not fit. */
function ViewPicker({
  views,
  view,
  onPick,
}: {
  views: readonly FigureView[];
  view: FigureView;
  onPick: (key: string) => void;
}) {
  const options = views.map(({ key, label }) => ({ value: key as string, label }));
  return (
    <>
      <Segmented
        options={options}
        value={view.key as string}
        onChange={onPick}
        className="max-lg:hidden"
      />
      <SelectField
        label={t('Colours show')}
        className="max-w-xs lg:hidden"
        value={view.key}
        options={options}
        onChange={(event) => onPick(event.target.value)}
      />
    </>
  );
}
