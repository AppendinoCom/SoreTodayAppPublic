import { useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthProvider';
import { takeReturnTo } from '../auth/returnTo';
import { PageLoader } from '../ui/States';
import { t } from '../text/text';

/** OAuth and e-mail links land here; Supabase finishes the session and the app moves on. */
export function AuthCallbackPage() {
  const { ready, session } = useAuth();
  const navigate = useNavigate();

  useEffect(() => {
    if (!ready) return;
    const timeout = window.setTimeout(
      () => navigate(session ? takeReturnTo() : '/login', { replace: true }),
      250,
    );
    return () => window.clearTimeout(timeout);
  }, [navigate, ready, session]);

  return <PageLoader label={t('Signing you in…')} />;
}
