import { RefreshCw } from 'lucide-react';
import { Link } from 'react-router-dom';
import { cn } from '../ui/cn';
import { programUpdatePath } from './paths';
import { useProgramUpdate } from './programUpdates';
import { t } from '../text/text';

/**
 * That there is a newer version of a program, and the way to what it changes. One the lifter
 * turned down stays there, only quieter. It is pressed on its own inside a row that is a link.
 */
export function ProgramUpdateLink({ programId }: { programId: string }) {
  const update = useProgramUpdate(programId);
  if (update === null) return null;
  return (
    <Link
      to={programUpdatePath(programId)}
      className={cn(
        'relative z-[1] inline-flex shrink-0 items-center gap-1.5 whitespace-nowrap py-1 text-body-sm lg:text-[13px]',
        update.is_kept ? 'text-mu hover:underline' : 'link',
      )}
    >
      <RefreshCw size={14} aria-hidden /> {t('Update available')}
    </Link>
  );
}
