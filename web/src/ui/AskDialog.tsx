import type { ReactNode } from 'react';
import { Modal } from './Overlay';
import { t } from '../text/text';

/** A dialog with one thing to give and the button that takes it. */
export function AskDialog({
  title,
  confirm,
  ready,
  onConfirm,
  onClose,
  children,
}: {
  title: string;
  confirm: string;
  ready: boolean;
  onConfirm: () => void;
  onClose: () => void;
  children: ReactNode;
}) {
  return (
    <Modal
      open
      title={title}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button type="button" className="btn btn-primary" disabled={!ready} onClick={onConfirm}>
            {confirm}
          </button>
        </>
      }
    >
      <form
        onSubmit={(event) => {
          event.preventDefault();
          if (ready) onConfirm();
        }}
      >
        {children}
      </form>
    </Modal>
  );
}
