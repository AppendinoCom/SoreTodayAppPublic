import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { TextField } from '../ui/Fields';
import { Modal } from '../ui/Overlay';
import { parseShareLink } from './shareLink';
import { t, tc } from '../text/text';

const FORM = 'open-link';

/** Opens the plan of a link; one of another server opens there. False when it is no such link. */
function useOpenPlan(): (text: string) => boolean {
  const navigate = useNavigate();
  return (text) => {
    const link = parseShareLink(text);
    if (link === null) return false;
    if (new URL(link.page).origin === window.location.origin) navigate(`/p/${link.slug}`);
    else window.open(link.page, '_blank', 'noopener,noreferrer');
    return true;
  };
}

function LinkForm({ onText, onClose }: { onText: (text: string) => void; onClose: () => void }) {
  const open = useOpenPlan();
  const [text, setText] = useState('');
  const [isWrong, setWrong] = useState(false);
  return (
    <form
      id={FORM}
      noValidate
      onSubmit={(event) => {
        event.preventDefault();
        if (open(text)) onClose();
        else setWrong(true);
      }}
    >
      <TextField
        label={t('The link someone sent you')}
        placeholder="https://…/p/…"
        inputMode="url"
        autoComplete="off"
        autoCapitalize="none"
        spellCheck={false}
        autoFocus
        value={text}
        aria-invalid={isWrong}
        onChange={(event) => {
          setText(event.target.value);
          onText(event.target.value);
          setWrong(false);
        }}
      />
      {isWrong && (
        <p role="alert" className="mt-1.5 text-[13px] text-rd">
          {t('This is not a link to a shared plan.')}
        </p>
      )}
    </form>
  );
}

/** Asks for a link someone sent. */
export function OpenLinkDialog({ onClose }: { onClose: () => void }) {
  const [isBlank, setBlank] = useState(true);
  return (
    <Modal
      open
      title={t('Open a shared plan')}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-ghost" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button type="submit" form={FORM} className="btn btn-primary" disabled={isBlank}>
            {tc('verb', 'Open')}
          </button>
        </>
      }
    >
      <LinkForm onText={(text) => setBlank(text.trim() === '')} onClose={onClose} />
    </Modal>
  );
}
