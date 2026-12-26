import { useInstance } from '../instance/useInstance';
import { offeredProviders } from './offeredProviders';
import { AuthShell, CodeForm, EmailForm, OAuthButtons, useLogin } from './LoginParts';

export function LoginPage() {
  const login = useLogin();
  const instance = useInstance();
  return (
    <AuthShell>
      <div>
        {login.step === 'email' ? (
          <EmailForm
            email={login.email}
            onEmail={login.setEmail}
            busy={login.busy !== null}
            onSubmit={() => void login.send()}
          />
        ) : (
          <CodeForm
            email={login.email}
            code={login.code}
            onCode={login.setCode}
            busy={login.busy !== null}
            verifying={login.busy === 'verify'}
            onSubmit={() => void login.verify()}
            onBack={() => {
              login.setStep('email');
              login.setCode('');
            }}
            onResend={() => void login.send()}
          />
        )}
        <OAuthButtons
          providers={offeredProviders(instance.data)}
          busy={login.busy}
          onOAuth={(provider) => void login.oauth(provider)}
        />
      </div>
    </AuthShell>
  );
}
