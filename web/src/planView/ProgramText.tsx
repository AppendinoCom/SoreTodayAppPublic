import { useState } from 'react';
import { cn } from '../ui/cn';
import { emphasised } from './planDay';
import { t } from '../text/text';

/** Longer than this a text opens cut. */
const LONG = 320;

/** A text of a program: its own lines, and its `**strong**` words. */
export function ProgramText({ text, className }: { text: string; className?: string }) {
  return (
    <p className={cn('whitespace-pre-line', className)}>
      {emphasised(text).map((piece, index) =>
        piece.isStrong ? (
          <strong key={index} className="font-semibold text-tx">
            {piece.text}
          </strong>
        ) : (
          piece.text
        ),
      )}
    </p>
  );
}

/** What the author says of the plan; a long text is cut until the reader asks for the rest. */
export function PlanDescription({ text }: { text: string }) {
  const [open, setOpen] = useState(false);
  const isLong = text.length > LONG;
  return (
    <div className="max-w-2xl text-body-sm text-mu">
      <ProgramText
        // Cut without its empty lines, so it never ends on one.
        text={isLong && !open ? text.replace(/\n{2,}/g, '\n') : text}
        className={cn(isLong && !open && 'line-clamp-4')}
      />
      {isLong && (
        <button
          type="button"
          className="link mt-1.5 text-[13px]"
          aria-expanded={open}
          onClick={() => setOpen(!open)}
        >
          {open ? t('Show less') : t('Show more')}
        </button>
      )}
    </div>
  );
}
