import { useState } from 'react';
import { config } from '../../config';
import { CodeBlock, CopyField } from '../../ui/CopyKit';
import { Segmented } from '../../ui/Segmented';
import { SectionCard } from '../../ui/States';
import { LANGUAGES, startExample, type Language } from './snippets';
import { t } from '../../text/text';

/** The first call: where the API is and a small program to begin with. */
export function StartSection() {
  const [language, setLanguage] = useState<Language>('curl');
  return (
    <SectionCard title={t('First call')}>
      <div className="space-y-5">
        <CopyField label={t('Base URL')} value={config.apiBaseUrl} />
        <Segmented options={LANGUAGES} value={language} onChange={setLanguage} />
        <CodeBlock code={startExample(language, config.apiBaseUrl)} label={t('Example')} />
      </div>
    </SectionCard>
  );
}
