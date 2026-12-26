import { useNavigate } from 'react-router-dom';
import type { Opens } from './ChartParts';

/** Whether a mark opens something itself; without either the click is its row's. */
export const canOpen = (opens: Opens | undefined): boolean =>
  opens?.to !== undefined || opens?.run !== undefined;

/** Goes where a mark leads, or does what it does. */
export function useOpen() {
  const navigate = useNavigate();
  return (opens: Opens | undefined) => {
    if (opens?.run) opens.run();
    else if (opens?.to !== undefined) void navigate(opens.to);
  };
}
