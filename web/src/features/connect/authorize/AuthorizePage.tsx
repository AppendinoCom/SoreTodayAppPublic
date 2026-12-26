import { useMutation, useQuery } from '@tanstack/react-query';
import { AlertTriangle, CornerUpLeft } from 'lucide-react';
import { useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { ApiProblem } from '../../../api/client';
import type { OAuthConsent } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { AuthFrame } from '../../../auth/LoginParts';
import { returnAsSomeoneElse } from '../../../auth/returnTo';
import { useSignOut } from '../../../auth/useSignOut';
import { hostedWeb } from '../../../hosted';
import { CapabilityNote } from '../../../instance/CapabilityNote';
import { NoticeLine } from '../../../ui/NoticeLine';
import { PageLoader } from '../../../ui/States';
import { cn } from '../../../ui/cn';
import {
  decisionOf,
  INCOMPLETE_LINK,
  refusalText,
  requestFrom,
  UNKNOWN_CHECKED_APP,
  type Access,
  type AuthorizeRequest,
} from './authorizeRequest';
import { CheckedAccess } from './CheckedAccess';
import { rich } from '../../../text/rich';
import { t } from '../../../text/text';

const ACCESS: Record<Access, { label: string; hint: string }> = {
  write: {
    label: t('Read and change'),
    hint: t('Also logs workouts, writes routines, programs and notes, and plans the week.'),
  },
  read: {
    label: t('Read only'),
    hint: t('Sees training, plans, body and wellness data. Cannot change anything.'),
  },
};

function AccessChoice({ value, onPick }: { value: Access; onPick: (access: Access) => void }) {
  return (
    <fieldset className="border-y border-line">
      <legend className="sr-only">{t('What the app may do')}</legend>
      {(Object.keys(ACCESS) as Access[]).map((access, index) => (
        <label
          key={access}
          className={cn('flex cursor-pointer gap-3 py-3', index > 0 && 'border-t border-line')}
        >
          <input
            type="radio"
            name="access"
            className="mt-1 h-4 w-4 shrink-0 self-start accent-[var(--ac)]"
            checked={value === access}
            onChange={() => onPick(access)}
          />
          <span>
            <span className="block text-sm font-semibold">{ACCESS[access].label}</span>
            <span className="mt-0.5 block text-[13px] text-mu">{ACCESS[access].hint}</span>
          </span>
        </label>
      ))}
    </fieldset>
  );
}

/** Whose account it is, and the way to another one that comes back here. */
function AccountLine() {
  const { user } = useAuth();
  const { pathname, search } = useLocation();
  const { signOut, question } = useSignOut(() => returnAsSomeoneElse(pathname + search));
  return (
    <>
      <div className="mt-1.5 text-center text-sm text-mu [overflow-wrap:anywhere]">
        {t('Your account: {email}.', { email: user?.email ?? t('signed in') })}{' '}
        <button type="button" className="link" onClick={signOut}>
          {t('Use another')}
        </button>
      </div>
      {question}
    </>
  );
}

function Refusal({ text, helpUrl }: { text: string; helpUrl?: string | undefined }) {
  return (
    <AuthFrame>
      <h1 className="mt-3 text-center text-2xl font-semibold tracking-tight">
        {t('This app cannot connect')}
      </h1>
      <p className="mt-2 text-center text-sm text-mu">{text}</p>
      {helpUrl ? (
        <a href={helpUrl} className="btn btn-secondary mt-5 w-full">
          {t('What this account has')}
        </a>
      ) : (
        <Link to="/connect" className="btn btn-secondary mt-5 w-full">
          {t('How to connect an app')}
        </Link>
      )}
    </AuthFrame>
  );
}

function Decided({ consent, allowed }: { consent: OAuthConsent; allowed: boolean }) {
  return (
    <AuthFrame>
      <h1 className="mt-3 text-center text-2xl font-semibold tracking-tight">
        {allowed
          ? t('{app} is connected', { app: consent.client_name })
          : t('Nothing was connected')}
      </h1>
      <p className="mt-2 text-center text-sm text-mu">
        {consent.on_device
          ? t('You can close this page and go back to the app.')
          : t('Going back to {address}…', { address: consent.redirect_host })}
      </p>
    </AuthFrame>
  );
}

/** Where the answer goes. The name is the app's own word; the address is what cannot be made up. */
function ReturnLine({ consent }: { consent: OAuthConsent }) {
  return (
    <NoticeLine icon={CornerUpLeft}>
      {consent.on_device
        ? t('You go back to a program on this device.')
        : rich(
            'You go back to <a>{address}</a>.',
            { a: (text) => <strong className="font-semibold">{text}</strong> },
            { address: consent.redirect_host },
          )}{' '}
      {t('Allow it only if you have just started connecting there.')}
    </NoticeLine>
  );
}

function Answers({ busy, onAnswer }: { busy: boolean; onAnswer: (allow: boolean) => void }) {
  return (
    <div className="flex gap-2">
      <button
        type="button"
        className="btn btn-secondary flex-1"
        disabled={busy}
        onClick={() => onAnswer(false)}
      >
        {t('Cancel')}
      </button>
      <button
        type="button"
        className="btn btn-primary flex-1"
        disabled={busy}
        onClick={() => onAnswer(true)}
      >
        {busy ? t('Connecting…') : t('Allow')}
      </button>
    </div>
  );
}

function Question({ request, consent }: { request: AuthorizeRequest; consent: OAuthConsent }) {
  const { api } = useAuth();
  const checked = consent.verified === null ? null : hostedWeb.verifiedApp(consent.verified);
  const mayWrite = consent.scopes.includes('write');
  const [access, setAccess] = useState<Access>(mayWrite ? 'write' : 'read');
  const decide = useMutation({
    mutationFn: (allow: boolean) =>
      api.own().post<{
        redirect_to: string;
      }>('/v1/oauth/decision', decisionOf(request, allow, checked ? null : access)),
    onSuccess: ({ redirect_to }) => window.location.assign(redirect_to),
  });
  if (decide.isSuccess) return <Decided consent={consent} allowed={decide.variables} />;
  return (
    <AuthFrame>
      <h1 className="mt-3 text-center text-2xl font-semibold tracking-tight [overflow-wrap:anywhere]">
        {t('Connect {app} to Sore Today?', { app: consent.client_name })}
      </h1>
      <AccountLine />
      <div className="mt-5 space-y-5">
        {checked ? (
          <CheckedAccess words={checked} />
        ) : mayWrite ? (
          <AccessChoice value={access} onPick={setAccess} />
        ) : (
          <p className="border-y border-line py-3 text-sm">{ACCESS.read.hint}</p>
        )}
        <ReturnLine consent={consent} />
        {/* A checked app needs nothing of the account; any other uses the API. */}
        {!checked && <CapabilityNote name="api" />}
        {decide.isError && (
          <NoticeLine icon={AlertTriangle} tone="bad">
            {refusalText(decide.error)}
          </NoticeLine>
        )}
        <Answers busy={decide.isPending} onAnswer={(allow) => decide.mutate(allow)} />
        <p className="text-[13px] text-mu">
          {t('The app never sees your password. Disconnect it any time in Connect AI.')}
        </p>
      </div>
    </AuthFrame>
  );
}

/** The page of the server about what the account has, when that is why it refuses. */
const helpUrlOf = (error: unknown): string | undefined =>
  error instanceof ApiProblem ? error.body.help_url : undefined;

/** Where an app sends a person to let it in: who asks, what for, and Allow or Cancel. */
export function AuthorizePage() {
  const { api } = useAuth();
  const request = requestFrom(useLocation().search);
  const consent = useQuery({
    queryKey: ['oauth-consent', request],
    enabled: request !== null,
    retry: false,
    queryFn: () => api.own().post<OAuthConsent>('/v1/oauth/consent', request),
  });
  if (request === null) return <Refusal text={INCOMPLETE_LINK} />;
  if (consent.isPending) return <PageLoader label={t('Reading what the app asks for…')} />;
  if (consent.isError)
    return <Refusal text={refusalText(consent.error)} helpUrl={helpUrlOf(consent.error)} />;
  // Nobody is asked to allow what the page cannot name.
  const { verified } = consent.data;
  if (verified !== null && hostedWeb.verifiedApp(verified) === null)
    return <Refusal text={UNKNOWN_CHECKED_APP} />;
  return <Question request={request} consent={consent.data} />;
}
