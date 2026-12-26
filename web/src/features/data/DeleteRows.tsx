import { useMutation, useQueryClient } from '@tanstack/react-query';
import { useState, type ReactNode } from 'react';
import type { DataDeletion, HistoryDeletion, WellnessDeletion } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { useNotice } from '../../ui/Notice';
import { DataRow } from './DataRow';
import { storedHistoryText, storedWellnessText } from './deleteText';
import { TypedDeleteDialog } from './TypedDeleteDialog';
import { useStoredData } from './useStoredData';
import { t } from '../../text/text';

/** Deletes at `path` and reads everything on the pages anew. */
function useDeletion<T>(path: string, done: (deleted: T) => string, onDone: () => void) {
  const { api } = useAuth();
  const client = useQueryClient();
  const notice = useNotice();
  return useMutation({
    mutationFn: () => api.delete<T>(path),
    onSuccess: async (deleted) => {
      notice.show(done(deleted));
      onDone();
      await client.invalidateQueries();
    },
    onError: (error) => notice.error(error),
  });
}

interface DeleteRowProps {
  label: string;
  /** What its button says to a screen reader. */
  deleteLabel: string;
  /** What is stored; null while it is read. */
  stored: string | null;
  isEmpty: boolean;
  onOpen: () => void;
  /** The question asked before anything is deleted. */
  children: ReactNode;
}

function DeleteRow({ label, deleteLabel, stored, isEmpty, onOpen, children }: DeleteRowProps) {
  return (
    <DataRow label={label} hint={<span className="tabular-nums">{stored ?? t('Counting…')}</span>}>
      <button
        type="button"
        className="btn btn-danger"
        aria-label={deleteLabel}
        disabled={isEmpty}
        onClick={onOpen}
      >
        {t('Delete')}
      </button>
      {children}
    </DataRow>
  );
}

/** Every workout with its sets; what the lifter plans and set up stays. */
export function DeleteHistoryRow() {
  const [open, setOpen] = useState(false);
  const stored = useStoredData();
  const close = () => setOpen(false);
  const remove = useDeletion<HistoryDeletion>(
    '/v1/training-history',
    () => t('Training history deleted'),
    close,
  );
  const text = stored && storedHistoryText(stored('workouts'), stored('logged_sets'));
  return (
    <DeleteRow
      label={t('Training history')}
      deleteLabel={t('Delete training history')}
      stored={text}
      isEmpty={stored?.('workouts') === 0}
      onOpen={() => setOpen(true)}
    >
      {open && (
        <TypedDeleteDialog
          title={t('Delete training history?')}
          confirmLabel={t('Delete for good')}
          pending={remove.isPending}
          onClose={close}
          onDelete={() => remove.mutate()}
        >
          <p>
            {t(
              'Every workout and logged set will be gone for good, here and with the next sync on your other devices. Your programs, exercises, notes and settings stay.',
            )}
          </p>
          {text && <p className="font-medium text-tx">{text}</p>}
        </TypedDeleteDialog>
      )}
    </DeleteRow>
  );
}

/** Every night, day and check-in; the health store on the phone keeps its own. */
export function DeleteWellnessRow() {
  const [open, setOpen] = useState(false);
  const stored = useStoredData();
  const close = () => setOpen(false);
  const remove = useDeletion<WellnessDeletion>(
    '/v1/wellness-data',
    () => t('Wellness data deleted'),
    close,
  );
  const text = stored && storedWellnessText(stored('wellness_days'), stored('wellness_check_ins'));
  return (
    <DeleteRow
      label={t('Wellness data')}
      deleteLabel={t('Delete wellness data')}
      stored={text}
      isEmpty={stored !== null && stored('wellness_days') + stored('wellness_check_ins') === 0}
      onOpen={() => setOpen(true)}
    >
      <ConfirmDialog
        open={open}
        danger
        busy={remove.isPending}
        title={t('Delete wellness data?')}
        confirmLabel={t('Delete')}
        body={
          <div className="space-y-2">
            <p>
              {t(
                'This removes every stored night and check-in from your account and, with the next sync, from your phone. Your workouts and body weight stay. Apple Health and Health Connect keep their own data.',
              )}
            </p>
            {text && <p className="font-medium text-tx">{text}</p>}
          </div>
        }
        onConfirm={() => remove.mutate()}
        onCancel={close}
      />
    </DeleteRow>
  );
}

/** All the lifter has but the settings; the account stays, to begin anew with. */
export function DeleteEverythingRow() {
  const [open, setOpen] = useState(false);
  const { managed } = useManagedByCoach();
  const close = () => setOpen(false);
  const remove = useDeletion<DataDeletion>('/v1/account/data', () => t('All data deleted'), close);
  return (
    <DataRow
      label={t('Everything')}
      hint={t(
        'Your plans, workouts, body weight, measurements and Wellness data. Settings and the account stay.',
      )}
    >
      <button
        type="button"
        className="btn btn-danger"
        aria-label={t('Delete everything')}
        onClick={() => setOpen(true)}
      >
        {t('Delete')}
      </button>
      {open && (
        <TypedDeleteDialog
          title={t('Delete everything?')}
          confirmLabel={t('Delete for good')}
          pending={remove.isPending}
          onClose={close}
          onDelete={() => remove.mutate()}
        >
          <p>
            {t(
              'Programs, routines, exercises, workouts, notes, gyms, body weight, measurements and Wellness data will be gone for good, here and with the next sync on your other devices. Your settings and your account stay. Progress photos are only on your phone and stay there.',
            )}
          </p>
          {managed && <p>{t('Your coach manages your plan: it stays with its exercises.')}</p>}
          <p>{t('Download a backup first if you may want them back.')}</p>
        </TypedDeleteDialog>
      )}
    </DataRow>
  );
}
