import { useEffect, useState } from 'react';
import { typedKilograms } from '../../../gyms/weights/weightLists';
import { displayedWeight, type WeightUnit } from '../../../prefs/appPrefs';
import { TextField } from '../../../ui/Fields';

/** The heaviest single weight the server keeps. */
const MAX_KG = 1000;

/**
 * One weight typed in the lifter's unit. It is taken once the field is left or Enter is pressed;
 * what is no weight, or what `onCommit` turns down, gives way to the weight before.
 */
export function WeightField({
  label,
  kilograms,
  unit,
  onCommit,
}: {
  label: string;
  kilograms: number;
  unit: WeightUnit;
  /** False when the weight cannot be. */
  onCommit: (kilograms: number) => boolean;
}) {
  const shown = String(Math.round(displayedWeight(kilograms, unit) * 100) / 100);
  const [text, setText] = useState(shown);
  useEffect(() => setText(shown), [shown]);
  const commit = () => {
    if (text === shown) return;
    const zero = /^0+([.,]0*)?$/.test(text.trim());
    const typed = zero ? 0 : typedKilograms(text, unit);
    if (typed === null || typed > MAX_KG || !onCommit(Math.round(typed * 1000) / 1000))
      setText(shown);
  };
  return (
    <TextField
      label={`${label} (${unit})`}
      inputMode="decimal"
      autoComplete="off"
      value={text}
      onChange={(event) => setText(event.target.value)}
      onBlur={commit}
      onKeyDown={(event) => event.key === 'Enter' && commit()}
    />
  );
}
