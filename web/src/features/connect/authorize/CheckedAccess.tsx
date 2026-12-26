import { BadgeCheck } from 'lucide-react';
import type { VerifiedAppWords } from '../../../hosting/hosted-web';
import { NoticeLine } from '../../../ui/NoticeLine';
import { t } from '../../../text/text';

/** What an app sees that the owner of this server has checked. There is nothing to choose. */
export function CheckedAccess({ words }: { words: VerifiedAppWords }) {
  return (
    <div className="space-y-3 border-y border-line py-3">
      <NoticeLine icon={BadgeCheck} tone="ac">
        {t('{app} is an app checked by Sore Today.', { app: words.name })}
      </NoticeLine>
      <div className="text-sm">
        <p className="font-semibold">{t('It will see')}</p>
        <ul className="mt-1 list-disc space-y-0.5 pl-5 marker:text-mu">
          {words.sees.map((thing) => (
            <li key={thing}>{thing}</li>
          ))}
        </ul>
        <p className="mt-2 text-[13px] text-mu">
          {t('Nothing else, and it cannot change anything.')}
        </p>
      </div>
    </div>
  );
}
