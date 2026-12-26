import type { ReactNode, SelectHTMLAttributes, TextareaHTMLAttributes } from 'react';
import type { InputHTMLAttributes } from 'react';
import { cn } from './cn';

interface FieldWrapProps {
  label: string;
  hint?: string | undefined;
  children: ReactNode;
  className?: string | undefined;
  /** The label is only read out: what the field holds says it to the eye. */
  isLabelHidden?: boolean | undefined;
}

export function FieldWrap({ label, hint, children, className, isLabelHidden }: FieldWrapProps) {
  return (
    <label className={cn('block', className)}>
      <span className={isLabelHidden ? 'sr-only' : 'label'}>{label}</span>
      {children}
      {hint && <span className="mt-1 block text-xs text-mu">{hint}</span>}
    </label>
  );
}

export function TextField({
  label,
  hint,
  className,
  ...input
}: InputHTMLAttributes<HTMLInputElement> & { label: string; hint?: string | undefined }) {
  return (
    <FieldWrap label={label} hint={hint} className={className}>
      <input className="field" {...input} />
    </FieldWrap>
  );
}

export function TextAreaField({
  label,
  hint,
  className,
  ...input
}: TextareaHTMLAttributes<HTMLTextAreaElement> & { label: string; hint?: string | undefined }) {
  return (
    <FieldWrap label={label} hint={hint} className={className}>
      <textarea className="field resize-y" {...input} />
    </FieldWrap>
  );
}

interface Option {
  value: string;
  label: string;
}

export function SelectField({
  label,
  hint,
  options,
  className,
  isLabelHidden,
  ...select
}: SelectHTMLAttributes<HTMLSelectElement> & {
  label: string;
  hint?: string | undefined;
  isLabelHidden?: boolean | undefined;
  options: readonly Option[];
}) {
  return (
    <FieldWrap {...{ label, hint, className, isLabelHidden }}>
      <select className="field" {...select}>
        {options.map((option) => (
          <option key={option.value} value={option.value}>
            {option.label}
          </option>
        ))}
      </select>
    </FieldWrap>
  );
}
