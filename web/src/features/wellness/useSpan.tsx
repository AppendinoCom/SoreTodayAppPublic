import { useSearchParams } from 'react-router-dom';
import { Segmented } from '../../ui/Segmented';
import { SPANS, spanOf } from '../../wellness/trends';

/** The range of the trends, in the address so that a page opened from a chart comes back to it. */
export function useSpan() {
  const [params, setParams] = useSearchParams();
  const span = spanOf(params.get('span'));
  const picker = (
    <Segmented
      options={SPANS}
      value={span.value}
      className="max-w-md"
      onChange={(value) =>
        setParams((now) => {
          const next = new URLSearchParams(now);
          next.set('span', value);
          return next;
        })
      }
    />
  );
  return { span, picker };
}
