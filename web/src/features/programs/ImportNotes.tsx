import { useLocation, useNavigate } from 'react-router-dom';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

/** What an import says it could not carry over, handed on with the address of the program. */
function warningsOf(state: unknown): string[] {
  const { importWarnings: warnings } = (state ?? {}) as { importWarnings?: unknown };
  return Array.isArray(warnings) ? warnings.filter((line) => typeof line === 'string') : [];
}

/** Shown once over a program just imported from a file that could not be taken over whole. */
export function ImportNotes() {
  const location = useLocation();
  const navigate = useNavigate();
  const warnings = warningsOf(location.state);
  if (warnings.length === 0) return null;
  const close = () => navigate(location.pathname + location.search, { replace: true, state: null });
  return (
    <Modal
      open
      title={t('Imported, with a few things to check')}
      onClose={close}
      footer={
        <button type="button" className="btn btn-secondary" onClick={close}>
          {t('Done')}
        </button>
      }
    >
      <ul className="divide-y divide-line text-[13.5px]">
        {warnings.map((line, index) => (
          <li key={index} className="py-2">
            {line}
          </li>
        ))}
      </ul>
    </Modal>
  );
}
