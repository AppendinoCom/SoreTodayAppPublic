import { ArrowLeft } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { useDesktop } from '../ui/useDesktop';
import { usePeriod } from './useStats';
import { t } from '../text/text';

/** The way back to Progress on the phone; on the desktop the parts over the page lead there. */
export function useBackToProgress(): ReactNode {
  const desktop = useDesktop();
  const { link } = usePeriod();
  if (desktop) return undefined;
  return (
    <Link to={link('/progress')} className="link inline-flex items-center gap-1 text-sm">
      <ArrowLeft size={14} /> {t('Progress')}
    </Link>
  );
}
