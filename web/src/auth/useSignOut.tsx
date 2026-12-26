import { useState, type ReactNode } from 'react';
import { hasUnsavedPage } from '../lib/useUnsavedWarning';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import { useAuth } from './AuthProvider';
import { lostLines, unsavedHere, waitingLine, type UnsavedHere } from './unsavedHere';
import { t } from '../text/text';

/** Signs out, and asks first only when something kept in this browser would be lost. */
export function useSignOut(onSignedOut?: () => void): { signOut: () => void; question: ReactNode } {
  const { user, signOut } = useAuth();
  const leave = () => void signOut().then(onSignedOut);
  const [unsaved, setUnsaved] = useState<UnsavedHere | null>(null);
  const lost = unsaved ? lostLines(unsaved) : [];
  const waiting = unsaved && waitingLine(unsaved);
  return {
    signOut: () => {
      const found = unsavedHere(localStorage, user?.id ?? '', hasUnsavedPage());
      if (lostLines(found).length > 0 || waitingLine(found) !== null) setUnsaved(found);
      else leave();
    },
    question: unsaved && (
      <ConfirmDialog
        open
        danger={lost.length > 0}
        title={lost.length > 0 ? t('Sign out and lose unsaved changes?') : t('Sign out?')}
        confirmLabel={t('Sign out')}
        body={
          <div className="space-y-2">
            {lost.length > 0 && (
              <ul className="space-y-1 text-tx">
                {lost.map((line) => (
                  <li key={line}>{line}</li>
                ))}
              </ul>
            )}
            {waiting && <p>{waiting}</p>}
          </div>
        }
        onConfirm={() => {
          setUnsaved(null);
          leave();
        }}
        onCancel={() => setUnsaved(null)}
      />
    ),
  };
}
