import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { SectionCard } from '../../ui/States';
import { rich } from '../../text/rich';
import { t, tc } from '../../text/text';

const Code = ({ children }: { children: ReactNode }) => (
  <code className="font-mono text-xs text-tx [overflow-wrap:anywhere]">{children}</code>
);
const tags = { c: (text: string) => <Code>{text}</Code> };

/** What a coach adds to a call. */
const ClientsFact = () => (
  <div>
    <dt>{t('Clients')}</dt>
    <dd>
      {rich(
        'Add <c>{header}</c> with the client’s user id to work on their training. <c>{call}</c> lists them.',
        tags,
        { header: 'X-SoreToday-Client', call: 'GET /v1/coach/overview' },
      )}
    </dd>
  </div>
);

const AssistantsCard = () => (
  <SectionCard title={t('Claude, ChatGPT and others')}>
    <p className="text-[13px] text-mu">
      {rich('Assistants need no key. You sign them in under <a>Connect AI</a>.', {
        a: (text) => (
          <Link to="/connect" className="link">
            {text}
          </Link>
        ),
      })}
    </p>
  </SectionCard>
);

/** What every program has to handle, and what coaches add to a call. */
export function GoodToKnow({ isCoach }: { isCoach: boolean }) {
  return (
    <>
      <SectionCard title={t('Good to know')}>
        <dl className="space-y-3 text-[13px] text-mu [&_dt]:font-medium [&_dt]:text-tx">
          <div>
            <dt>{tc('access', 'Key')}</dt>
            <dd>
              {rich(
                'Send it as <c>{header}</c>. It opens your account only, so keep it out of web pages and repositories.',
                tags,
                { header: 'Authorization: Bearer stk_…' },
              )}
            </dd>
          </div>
          <div>
            <dt>{t('Units and dates')}</dt>
            <dd>
              {rich(
                'Weights are kilograms. Days are <c>{format}</c>, times are ISO 8601 in UTC.',
                tags,
                { format: 'YYYY-MM-DD' },
              )}
            </dd>
          </div>
          <div>
            <dt>{t('Errors')}</dt>
            <dd>
              {rich(
                'JSON with <c>{status}</c>, <c>{title}</c> and a <c>{code}</c> your program can check. 403 means the key may only read.',
                tags,
                { status: 'status', title: 'title', code: 'code' },
              )}
            </dd>
          </div>
          <div>
            <dt>{t('Too many calls')}</dt>
            <dd>
              {rich('429 with <c>{header}</c>: wait that many seconds.', tags, {
                header: 'Retry-After',
              })}
            </dd>
          </div>
          {isCoach && <ClientsFact />}
        </dl>
      </SectionCard>
      <AssistantsCard />
    </>
  );
}
