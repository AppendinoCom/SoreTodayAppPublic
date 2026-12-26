import { createContext, useContext, type ReactNode } from 'react';
import { effortOf, type EffortShown } from './effort';
import { usePreferences } from './PreferencesProvider';

const EffortContext = createContext<EffortShown | undefined>(undefined);

/** Shows effort below as a program, routine or workout chose for itself (`own`). */
export function EffortFor({ own, children }: { own: unknown; children: ReactNode }) {
  const { prefs } = usePreferences();
  return <EffortContext.Provider value={effortOf(prefs, own)}>{children}</EffortContext.Provider>;
}

/** The scale effort shows on here, null for not at all: as decided above, else by the setting. */
export function useEffortShown(): EffortShown {
  const decided = useContext(EffortContext);
  const { prefs } = usePreferences();
  return decided === undefined ? effortOf(prefs) : decided;
}
