import { Check, Copy } from 'lucide-react';
import { useEffect, useState } from 'react';
import { useNotice } from './Notice';
import { cn } from './cn';
import { t } from '../text/text';

export function CopyButton({
  text,
  label = t('Copy'),
  className = 'btn btn-secondary btn-sm',
}: {
  text: string;
  label?: string;
  className?: string | undefined;
}) {
  const notice = useNotice();
  const [copied, setCopied] = useState(false);
  useEffect(() => setCopied(false), [text]);
  const copy = async () => {
    try {
      await navigator.clipboard.writeText(text);
      setCopied(true);
    } catch {
      notice.show(t('Could not copy automatically; select the text and copy it'), 'error');
    }
  };
  return (
    <button
      type="button"
      className={className}
      onClick={() => void copy()}
      aria-label={copied ? t('{label} (copied)', { label }) : label}
    >
      {copied ? <Check size={14} /> : <Copy size={14} />} {copied ? t('Copied') : label}
    </button>
  );
}

export function CopyField({ label, value }: { label: string; value: string }) {
  return (
    <div>
      <p className="label">{label}</p>
      <div className="flex flex-wrap items-center gap-2 rounded-2xl bg-seg p-3 lg:rounded-none lg:border-b lg:border-line lg:bg-transparent lg:px-0 lg:py-1.5">
        <code className="min-w-0 flex-1 break-all font-mono text-xs text-tx">{value}</code>
        <CopyButton text={value} />
      </div>
    </div>
  );
}

export function CodeBlock({ code, label }: { code: string; label?: string | undefined }) {
  return (
    <div className="overflow-hidden rounded-2xl border border-bd bg-seg lg:rounded-none lg:border-0 lg:border-y lg:border-line lg:bg-transparent">
      <div className="flex items-center justify-between gap-2 border-b border-divider px-3 py-2 lg:border-0 lg:px-0 lg:pb-0">
        <span className={cn('text-xs font-medium text-mu', !label && 'sr-only')}>{label}</span>
        <CopyButton text={code} />
      </div>
      <pre className="scrollbar-thin overflow-x-auto p-3 font-mono lg:px-0 text-xs leading-relaxed text-tx">
        <code>{code}</code>
      </pre>
    </div>
  );
}
