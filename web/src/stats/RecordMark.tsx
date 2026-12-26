import { Trophy } from 'lucide-react';
import { cn } from '../ui/cn';
import { t } from '../text/text';

/** That this very set is a record; in a list of sets the cup alone says it. */
export const RecordMark = ({ short = false }: { short?: boolean }) => (
  <span
    className={cn(
      'inline-flex items-center gap-1 font-medium text-tx',
      short ? 'ml-0.5 align-[-1px]' : 'align-bottom',
    )}
  >
    <Trophy size={13} className="text-am" aria-hidden />
    <span className={cn(short && 'sr-only')}>{t('Record')}</span>
  </span>
);
