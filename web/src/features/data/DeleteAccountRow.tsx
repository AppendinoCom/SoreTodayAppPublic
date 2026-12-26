import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { AccountDeletion } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useNotice } from '../../ui/Notice';
import { DataRow } from './DataRow';
import { accountDeletedText } from './deleteText';
import { TypedDeleteDialog } from './TypedDeleteDialog';
import { t } from '../../text/text';

/** The whole account with everything the server holds for it. */
export function DeleteAccountRow() {
  const { api, user, signOut } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const [open, setOpen] = useState(false);
  const remove = useMutation({
    mutationFn: () => api.delete<AccountDeletion>('/v1/account'),
    onSuccess: async (deletion) => {
      queryClient.clear();
      await signOut();
      navigate('/login', { replace: true });
      notice.show(accountDeletedText(deletion), 'info');
    },
    onError: (error) => notice.error(error),
  });
  return (
    <DataRow
      label={t('Account')}
      hint={
        user?.email
          ? t('{email} with everything synced to it. Data on your phone stays there.', {
              email: user.email,
            })
          : t('Your account with everything synced to it. Data on your phone stays there.')
      }
    >
      <button
        type="button"
        className="btn btn-danger"
        aria-label={t('Delete account')}
        onClick={() => setOpen(true)}
      >
        {t('Delete')}
      </button>
      {open && (
        <TypedDeleteDialog
          title={t('Delete your account?')}
          confirmLabel={t('Delete account')}
          pending={remove.isPending}
          onClose={() => setOpen(false)}
          onDelete={() => remove.mutate()}
        >
          <p>
            {t(
              'Every workout, routine, program, plan item, weigh-in, measurement, wellness day, shared link and API key on the server will be deleted, and your sign-in with them.',
            )}
          </p>
          <p>
            {t(
              'Data on your phone stays there and is not uploaded again unless someone signs in on it.',
            )}
          </p>
        </TypedDeleteDialog>
      )}
    </DataRow>
  );
}
