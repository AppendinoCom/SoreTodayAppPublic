import { useEffect, useRef } from 'react';
import { useSearchParams } from 'react-router-dom';

/** Opens a dialog when the address asks for it (`log=1`), and takes that out of the address. */
export function useOpenFromAddress(name: string, open: () => void): void {
  const [params, setParams] = useSearchParams();
  const asked = params.has(name);
  const latest = useRef(open);
  useEffect(() => {
    latest.current = open;
  });
  useEffect(() => {
    if (!asked) return;
    latest.current();
    setParams(
      (old) => {
        old.delete(name);
        return old;
      },
      { replace: true },
    );
  }, [asked, name, setParams]);
}
