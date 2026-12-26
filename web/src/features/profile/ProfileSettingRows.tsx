import { useEffect, useState } from 'react';
import type { LucideIcon } from 'lucide-react';
import { ROW, RowText, type Tone } from '../../ui/SettingsKit';

interface NumberSettingRowProps {
  icon: LucideIcon;
  tone?: Tone;
  title: string;
  subtitle?: string | undefined;
  value: number | null;
  min: number;
  max: number;
  step?: number | undefined;
  nullable?: boolean | undefined;
  suffix?: string | undefined;
  onSave: (value: number | null) => void;
}

/** A settings row whose value is edited inline as a number (blank clears it). */
export function NumberSettingRow(props: NumberSettingRowProps) {
  const {
    icon,
    tone = 'ac',
    title,
    subtitle,
    value,
    min,
    max,
    step = 1,
    nullable = true,
    suffix,
    onSave,
  } = props;
  const [text, setText] = useState(value === null ? '' : String(value));
  useEffect(() => {
    setText(value === null ? '' : String(value));
  }, [value]);
  const commit = () => {
    const trimmed = text.trim();
    if (trimmed === '') {
      if (nullable) onSave(null);
      else setText(String(value ?? min));
      return;
    }
    const parsed = Number(trimmed);
    if (!Number.isFinite(parsed) || parsed < min || parsed > max) {
      setText(value === null ? '' : String(value));
      return;
    }
    if (parsed !== value) onSave(parsed);
  };
  return (
    <div className={ROW}>
      <RowText icon={icon} tone={tone} title={title} subtitle={subtitle} />
      <span className="flex shrink-0 items-center gap-1.5">
        <input
          className="field w-24 py-1.5 text-right tabular-nums text-sm"
          inputMode="decimal"
          step={step}
          value={text}
          placeholder="–"
          onChange={(event) => setText(event.target.value)}
          onBlur={commit}
          onKeyDown={(event) => {
            if (event.key === 'Enter') (event.target as HTMLInputElement).blur();
          }}
        />
        {suffix && <span className="w-6 text-xs text-mu">{suffix}</span>}
      </span>
    </div>
  );
}

export function SelectSettingRow({
  icon,
  tone = 'ac',
  title,
  subtitle,
  value,
  options,
  onChange,
}: {
  icon: LucideIcon;
  tone?: Tone;
  title: string;
  subtitle?: string | undefined;
  value: string;
  options: Array<{ value: string; label: string }>;
  onChange: (value: string) => void;
}) {
  return (
    <div className={ROW}>
      <RowText icon={icon} tone={tone} title={title} subtitle={subtitle} />
      <select
        className="field w-40 shrink-0 py-1.5 text-sm"
        value={value}
        onChange={(event) => onChange(event.target.value)}
      >
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
    </div>
  );
}
