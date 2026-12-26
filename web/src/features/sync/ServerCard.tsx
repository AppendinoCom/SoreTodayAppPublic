import { ExternalLink } from 'lucide-react';
import { config } from '../../config';
import { useInstance } from '../../instance/useInstance';
import { SectionCard } from '../../ui/States';
import { t } from '../../text/text';

function hostOf(url: string): string {
  try {
    return new URL(url).host;
  } catch {
    return url;
  }
}

/** Which server this portal talks to, and where its source code is (AGPL-3.0 §13). */
export function ServerCard() {
  const instance = useInstance();
  const name = instance.data?.name;
  const source = instance.data?.urls.source ?? null;
  return (
    <SectionCard title={t('Server')}>
      <dl className="grid grid-cols-[auto_1fr] gap-x-4 gap-y-2 text-sm">
        <dt className="text-mu">{t('Name')}</dt>
        <dd className="min-w-0 truncate">{name ?? '—'}</dd>
        <dt className="text-mu">{t('Address')}</dt>
        <dd className="min-w-0 truncate font-mono text-xs leading-5">
          {hostOf(config.apiBaseUrl)}
        </dd>
      </dl>
      {source && (
        <a
          href={source}
          target="_blank"
          rel="noreferrer"
          className="link mt-3 inline-flex items-center gap-1 text-sm"
        >
          {t('Source code')} <ExternalLink size={13} />
        </a>
      )}
    </SectionCard>
  );
}
