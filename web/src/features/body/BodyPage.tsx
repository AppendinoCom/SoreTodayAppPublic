import { ArrowLeft } from 'lucide-react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { usePeriod } from '../../stats/useStats';
import { Segmented } from '../../ui/Segmented';
import { PageHeader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { MeasuresView } from './measures/MeasuresView';
import { MEASURE_KINDS, measureName } from '../../stats/measures';
import { WeightView } from './weight/WeightView';
import { t } from '../../text/text';

type View = 'weight' | 'measurements';

const VIEWS = [
  { value: 'weight', label: t('Weight') },
  { value: 'measurements', label: t('Measurements') },
] as const;

/** The body weight and the measurements, each with its course over the picked period. */
export function BodyPage() {
  const [params, setParams] = useSearchParams();
  const view: View = params.get('view') === 'measurements' ? 'measurements' : 'weight';
  const measure = MEASURE_KINDS.find((kind) => kind === params.get('measure'));
  const isDetail = view === 'measurements' && measure !== undefined;
  const setView = (next: View) =>
    setParams((old) => {
      const changed = new URLSearchParams(old);
      changed.delete('measure');
      if (next === 'weight') changed.delete('view');
      else changed.set('view', next);
      return changed;
    });
  const tabs = (
    <Segmented
      options={VIEWS}
      value={view}
      onChange={setView}
      className="w-full max-w-md lg:-mb-px lg:w-auto"
    />
  );
  return (
    <>
      <PageHeader title={isDetail ? measureName(measure) : t('Body')} back={useBack(isDetail)} />
      {view === 'weight' ? (
        <WeightView tabs={tabs} />
      ) : (
        <MeasuresView tabs={tabs} measure={measure} />
      )}
    </>
  );
}

function useBack(isDetail: boolean) {
  const navigate = useNavigate();
  const desktop = useDesktop();
  const { link } = usePeriod();
  if (isDetail)
    return (
      <Link
        to={link('/body?view=measurements')}
        className="link inline-flex items-center gap-1 text-sm"
      >
        <ArrowLeft size={14} /> {t('Measurements')}
      </Link>
    );
  if (desktop) return undefined;
  return (
    <button
      type="button"
      className="link inline-flex items-center gap-1 text-sm"
      onClick={() => navigate(-1)}
    >
      <ArrowLeft size={14} /> {t('Back')}
    </button>
  );
}
