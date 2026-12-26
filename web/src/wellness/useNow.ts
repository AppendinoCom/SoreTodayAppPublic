import { useEffect, useState } from 'react';

const MINUTE = 60_000;

/** The time, a minute exact, for what moves with the clock while the page stays open. */
export function useNow(): Date {
  const [now, setNow] = useState(() => new Date());
  useEffect(() => {
    const timer = window.setInterval(() => setNow(new Date()), MINUTE);
    return () => window.clearInterval(timer);
  }, []);
  return now;
}
