import { RefreshCw } from 'lucide-react';
import { AuthFrame } from '../../auth/LoginParts';
import { errorMessage } from '../../ui/Notice';
import { t } from '../../text/text';

interface OpeningErrorProps {
  error: unknown;
  onRetry: () => void;
  /** For a coach who acts for a client: the server may let them in no more, but still home. */
  onLeaveClient?: (() => void) | undefined;
}

/** The portal did not open: nothing of it is there yet, so it stands on the login page's frame. */
export function OpeningError({ error, onRetry, onLeaveClient }: OpeningErrorProps) {
  return (
    <AuthFrame>
      <div role="alert">
        <h1 className="mt-3 text-center text-2xl font-semibold tracking-tight">
          {t('Sore Today did not open')}
        </h1>
        <p className="mt-1 text-center text-sm text-mu">{errorMessage(error)}</p>
      </div>
      <button type="button" className="btn btn-primary mt-6 w-full" onClick={onRetry}>
        <RefreshCw size={15} /> {t('Try again')}
      </button>
      {onLeaveClient && (
        <button type="button" className="btn btn-secondary mt-2 w-full" onClick={onLeaveClient}>
          {t('Exit client view')}
        </button>
      )}
    </AuthFrame>
  );
}
