import { AlertTriangle, ArrowLeft } from 'lucide-react';
import { useState, type FormEvent, type ReactNode } from 'react';
import { config } from '../config';
import { useNotice } from '../ui/Notice';
import { NoticeLine } from '../ui/NoticeLine';
import { Spinner } from '../ui/States';
import { useAuth } from './AuthProvider';
import type { OAuthProviderName } from './supabase';
import { LanguageSelect } from '../ui/LanguageSelect';
import { rich } from '../text/rich';
import { t } from '../text/text';

export type LoginStep = 'email' | 'code';

function GoogleMark() {
  return (
    <svg width="17" height="17" viewBox="0 0 24 24" aria-hidden>
      <path
        fill="#4285F4"
        d="M23.5 12.3c0-.9-.1-1.5-.2-2.3H12v4.4h6.5c-.1 1.1-.8 2.7-2.4 3.8l3.7 2.9c2.2-2 3.7-5 3.7-8.8Z"
      />
      <path
        fill="#34A853"
        d="M12 24c3.2 0 6-1.1 7.9-2.9l-3.7-2.9c-1 .7-2.4 1.2-4.2 1.2-3.2 0-5.9-2.1-6.8-5l-3.9 3C3.2 21.3 7.3 24 12 24Z"
      />
      <path
        fill="#FBBC05"
        d="M5.2 14.4c-.3-.8-.4-1.6-.4-2.4s.2-1.7.4-2.4l-3.9-3C.5 8.2 0 10 0 12s.5 3.8 1.3 5.4l3.9-3Z"
      />
      <path
        fill="#EA4335"
        d="M12 4.6c2.3 0 3.8 1 4.7 1.8l3.4-3.3C18 1.2 15.2 0 12 0 7.3 0 3.2 2.7 1.3 6.6l3.9 3c.9-2.9 3.6-5 6.8-5Z"
      />
    </svg>
  );
}

function AppleMark() {
  return (
    <svg width="17" height="17" viewBox="0 0 24 24" fill="currentColor" aria-hidden>
      <path d="M16.4 12.8c0-2.5 2-3.7 2.1-3.8-1.2-1.7-3-1.9-3.6-2-1.5-.2-3 .9-3.8.9-.8 0-2-.9-3.3-.9-1.7 0-3.3 1-4.2 2.5-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.2 2.5 1.3-.1 1.8-.8 3.3-.8 1.5 0 2 .8 3.4.8 1.4 0 2.3-1.2 3.1-2.5 1-1.5 1.4-3 1.4-3-.1 0-2.9-1.1-2.9-4.4ZM14 5.4c.7-.9 1.2-2.1 1.1-3.4-1.1 0-2.4.7-3.2 1.6-.7.8-1.3 2.1-1.1 3.3 1.2.1 2.4-.6 3.2-1.5Z" />
    </svg>
  );
}

/**
 * The page outside the portal: one narrow column in the middle. The mark, the title and the line
 * under it are centred; what a person fills in or reads through starts on the left.
 */
export function AuthFrame({ children }: { children: ReactNode }) {
  return (
    <main className="flex min-h-screen items-center justify-center px-4 py-10">
      <div className="w-full max-w-[360px]">
        <img src="/brand-mark.png" alt="" className="mx-auto h-12 w-12 object-contain" />
        {children}
      </div>
    </main>
  );
}

export function AuthShell({ children }: { children: ReactNode }) {
  return (
    <AuthFrame>
      <div className="mb-6">
        <h1 className="mt-3 text-center text-2xl font-semibold tracking-tight">
          {t('Sign in to Sore Today')}
        </h1>
        <p className="mt-1 text-center text-sm text-mu">
          {t('Use the same account as in the app.')}
        </p>
      </div>
      {!config.configured && (
        <NoticeLine icon={AlertTriangle} tone="warn" className="mb-4">
          {t('Sign-in is not set up on this server.')}
        </NoticeLine>
      )}
      {children}
      <div className="mt-8 flex justify-center">
        <LanguageSelect />
      </div>
    </AuthFrame>
  );
}

interface EmailFormProps {
  email: string;
  onEmail: (value: string) => void;
  busy: boolean;
  onSubmit: () => void;
}

export function EmailForm({ email, onEmail, busy, onSubmit }: EmailFormProps) {
  return (
    <form
      onSubmit={(event: FormEvent) => {
        event.preventDefault();
        onSubmit();
      }}
      className="space-y-4"
    >
      <label className="block">
        <span className="label">{t('E-mail address')}</span>
        <input
          className="field"
          type="email"
          autoComplete="email"
          required
          placeholder="you@example.com"
          value={email}
          onChange={(event) => onEmail(event.target.value)}
        />
      </label>
      <button type="submit" className="btn btn-primary w-full" disabled={busy || !email.trim()}>
        {busy && <Spinner className="h-4 w-4" />}
        {t('Send sign-in code')}
      </button>
    </form>
  );
}

interface CodeFormProps {
  email: string;
  code: string;
  onCode: (value: string) => void;
  busy: boolean;
  verifying: boolean;
  onSubmit: () => void;
  onBack: () => void;
  onResend: () => void;
}

export function CodeForm({
  email,
  code,
  onCode,
  busy,
  verifying,
  onSubmit,
  onBack,
  onResend,
}: CodeFormProps) {
  return (
    <form
      onSubmit={(event: FormEvent) => {
        event.preventDefault();
        onSubmit();
      }}
      className="space-y-4"
    >
      <p className="text-center text-sm text-mu">
        {rich(
          'We sent a one-time code to <a>{email}</a>.',
          { a: (text) => <strong className="font-medium text-tx">{text}</strong> },
          { email },
        )}
      </p>
      <label className="block">
        <span className="label">{t('One-time code')}</span>
        <input
          className="field font-mono tracking-[0.25em]"
          inputMode="numeric"
          autoComplete="one-time-code"
          required
          placeholder="123456"
          value={code}
          onChange={(event) => onCode(event.target.value)}
        />
      </label>
      <button type="submit" className="btn btn-primary w-full" disabled={busy || !code.trim()}>
        {verifying && <Spinner className="h-4 w-4" />}
        {t('Sign in')}
      </button>
      <div className="flex items-center justify-between text-sm">
        <button type="button" className="link inline-flex items-center gap-1" onClick={onBack}>
          <ArrowLeft size={14} /> {t('Change e-mail')}
        </button>
        <button type="button" className="link" disabled={busy} onClick={onResend}>
          {t('Send a new code')}
        </button>
      </div>
    </form>
  );
}

const PROVIDERS: Record<OAuthProviderName, { label: string; mark: ReactNode }> = {
  google: { label: t('Continue with Google'), mark: <GoogleMark /> },
  apple: { label: t('Continue with Apple'), mark: <AppleMark /> },
};

/** The ways to sign in besides e-mail that this server has on; nothing without one. */
export function OAuthButtons({
  providers,
  busy,
  onOAuth,
}: {
  providers: readonly OAuthProviderName[];
  busy: string | null;
  onOAuth: (provider: OAuthProviderName) => void;
}) {
  if (providers.length === 0) return null;
  return (
    <>
      <div className="my-5 flex items-center gap-3 text-xs text-mu">
        <span className="h-px flex-1 bg-line" />
        {t('or')}
        <span className="h-px flex-1 bg-line" />
      </div>
      <div className="grid gap-2">
        {providers.map((provider) => (
          <button
            key={provider}
            type="button"
            className="btn btn-secondary w-full"
            disabled={busy !== null}
            onClick={() => onOAuth(provider)}
          >
            {busy === provider ? <Spinner className="h-4 w-4" /> : PROVIDERS[provider].mark}
            {PROVIDERS[provider].label}
          </button>
        ))}
      </div>
    </>
  );
}

/** Email code and OAuth state; shared by the login card. */
export function useLogin() {
  const { sendEmailCode, verifyEmailCode, signInWithProvider } = useAuth();
  const notice = useNotice();
  const [step, setStep] = useState<LoginStep>('email');
  const [email, setEmail] = useState('');
  const [code, setCode] = useState('');
  const [busy, setBusy] = useState<string | null>(null);

  const run = async (key: string, work: () => Promise<void>) => {
    setBusy(key);
    notice.clear();
    try {
      await work();
    } catch (error) {
      notice.error(error);
    } finally {
      setBusy(null);
    }
  };
  const send = () =>
    run('send', async () => {
      await sendEmailCode(email.trim());
      setStep('code');
      notice.show(t('We sent a sign-in code to your e-mail'), 'info');
    });
  const verify = () => run('verify', () => verifyEmailCode(email.trim(), code.trim()));
  const oauth = (provider: OAuthProviderName) => run(provider, () => signInWithProvider(provider));
  return { step, setStep, email, setEmail, code, setCode, busy, send, verify, oauth };
}
