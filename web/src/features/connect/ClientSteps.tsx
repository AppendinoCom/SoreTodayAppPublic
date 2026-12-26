import { ArrowUpRight } from 'lucide-react';
import { useState } from 'react';
import { CodeBlock, CopyField } from '../../ui/CopyKit';
import { Segmented } from '../../ui/Segmented';
import { SectionCard } from '../../ui/States';
import { clientGuides, type ClientGuide, type ClientId } from './clients';
import { t } from '../../text/text';

function Guide({ guide }: { guide: ClientGuide }) {
  return (
    <div className="space-y-4">
      <ol className="list-decimal space-y-2 pl-5 text-sm marker:text-mu">
        {guide.steps.map((step) => (
          <li key={step} className="pl-1">
            {step}
          </li>
        ))}
      </ol>
      {guide.opens && (
        <a
          href={guide.opens.url}
          target={guide.opens.url.startsWith('https:') ? '_blank' : undefined}
          rel="noreferrer"
          className="btn btn-secondary"
        >
          {guide.opens.label} <ArrowUpRight size={14} />
        </a>
      )}
      {guide.code && <CodeBlock code={guide.code.text} label={guide.code.label} />}
      {guide.note && <p className="text-[13px] text-mu">{guide.note}</p>}
    </div>
  );
}

/** Adding the server by hand: the address, and the steps of the chosen assistant. */
export function ClientSteps({ url }: { url: string }) {
  const guides = clientGuides(url);
  const [active, setActive] = useState<ClientId>('claude');
  const guide = guides.find(({ id }) => id === active);
  return (
    <SectionCard title={t('Add it yourself')}>
      <div className="space-y-5">
        <CopyField label={t('Server address')} value={url} />
        {/* Eight names do not fit beside each other on a phone. */}
        <select
          className="field lg:hidden"
          aria-label={t('Your assistant')}
          value={active}
          onChange={(event) => setActive(event.target.value as ClientId)}
        >
          {guides.map(({ id, label }) => (
            <option key={id} value={id}>
              {label}
            </option>
          ))}
        </select>
        <Segmented
          className="hidden lg:flex"
          options={guides.map(({ id, label }) => ({ value: id, label }))}
          value={active}
          onChange={setActive}
        />
        {guide && <Guide key={guide.id} guide={guide} />}
      </div>
    </SectionCard>
  );
}
