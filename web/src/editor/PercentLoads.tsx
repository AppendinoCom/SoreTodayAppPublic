import { createContext, useContext, useMemo, type ReactNode } from 'react';
import type { PlanLoad } from '../api/types';
import { usePreferences } from '../prefs/PreferencesProvider';
import type { SlotDocument } from './model';
import {
  loadOf,
  maxText,
  percentWords,
  readPercent,
  weightText,
  workingPercents,
  type PercentWords,
} from './percent';

const NONE: readonly PlanLoad[] = [];
const LoadsContext = createContext<readonly PlanLoad[]>(NONE);

/** What the percentages of the plan below come to, as the server says (`percent_loads`). */
export function PercentLoadsFor({
  loads,
  children,
}: {
  loads: readonly PlanLoad[] | undefined;
  children: ReactNode;
}) {
  return <LoadsContext.Provider value={loads ?? NONE}>{children}</LoadsContext.Provider>;
}

/** The words for a slot's percentages, with their weights in the lifter's unit. */
export function usePercentWords(nameOf: (id: string) => string | undefined): PercentWords {
  const loads = useContext(LoadsContext);
  const { weightUnit: unit } = usePreferences().prefs;
  return useMemo(() => percentWords({ loads, unit, nameOf }), [loads, unit, nameOf]);
}

/** What the server knows of the maximum behind a slot, and what one percentage of it weighs. */
export function useSlotLoad(slot: SlotDocument) {
  const load = loadOf(useContext(LoadsContext), slot);
  const { weightUnit: unit } = usePreferences().prefs;
  return {
    /** What is known of the maximum itself. */
    about: maxText(load, slot, unit),
    /** The weights of all the working sets together. */
    weight: weightText(load, workingPercents(slot), unit),
    weightOf: (percent: string | undefined): string | null => {
      const target = readPercent(percent);
      return target && weightText(load, [target], unit);
    },
  };
}
