import { OptionMenu } from '../ui/OptionMenu';
import type { SlotDocument } from './model';
import { slotRules, wholeRules, withRule, type Whole } from './rules';
import { t } from '../text/text';

/** The rule of an exercise, or its day's or routine's; nothing where no rule could be followed. */
export function SlotRule({
  slot,
  whole,
  onChange,
  className,
}: {
  slot: SlotDocument;
  whole: Whole;
  onChange: (change: (slot: SlotDocument) => SlotDocument) => void;
  className?: string | undefined;
}) {
  return (
    <OptionMenu
      label={t('Progression')}
      options={slotRules(slot, whole)}
      value={slot.progression ?? ''}
      onPick={(rule) => onChange((entry) => withRule(entry, rule))}
      className={className}
    />
  );
}

/** The rule for every exercise of a routine or a day that has none of its own. */
export function WholeRule({
  what,
  rule,
  onPick,
  className,
}: {
  what: Whole['what'];
  rule: string | undefined;
  onPick: (rule: string) => void;
  className?: string | undefined;
}) {
  return (
    <OptionMenu
      label={what === 'routine' ? t('Progression of the routine') : t('Progression of the day')}
      options={wholeRules(rule)}
      value={rule ?? 'none'}
      onPick={onPick}
      className={className}
    />
  );
}
