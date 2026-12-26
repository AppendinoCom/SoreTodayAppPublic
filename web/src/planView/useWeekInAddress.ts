import { useSearchParams } from 'react-router-dom';

/**
 * The week the address asks for, `first` where it asks for none; a week further is not a step of
 * its own to go back over.
 */
export function useWeekInAddress(first: number) {
  const [params, setParams] = useSearchParams();
  const asked = Number(params.get('week') ?? first);
  return {
    week: Number.isInteger(asked) && asked >= 1 ? asked : first,
    setWeek: (week: number) =>
      setParams(
        (old) => {
          const next = new URLSearchParams(old);
          if (week === first) next.delete('week');
          else next.set('week', String(week));
          return next;
        },
        { replace: true, preventScrollReset: true },
      ),
  };
}
