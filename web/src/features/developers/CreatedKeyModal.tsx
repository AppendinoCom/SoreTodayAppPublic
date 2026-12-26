import { KeyRound } from 'lucide-react';
import type { CreatedApiKey } from '../../api/types';
import { config } from '../../config';
import { CodeBlock, CopyField } from '../../ui/CopyKit';
import { NoticeLine } from '../../ui/NoticeLine';
import { Modal } from '../../ui/Overlay';
import { KEY_VARIABLE } from './snippets';
import { t } from '../../text/text';

/** The new key, shown this once, and a call that proves it works. */
export function CreatedKeyModal({
  created,
  onClose,
}: {
  created: CreatedApiKey | null;
  onClose: () => void;
}) {
  return (
    <Modal
      open={created !== null}
      title={t('Copy your new API key')}
      onClose={onClose}
      large
      footer={
        <button type="button" className="btn btn-primary" onClick={onClose}>
          {t('I have stored it')}
        </button>
      }
    >
      {created && (
        <div className="space-y-4">
          <NoticeLine icon={KeyRound} tone="warn">
            {t(
              'Store it in a password manager now. The server keeps only its hash and cannot show it again.',
            )}
          </NoticeLine>
          <CopyField
            label={t(
              created.scopes.includes('write') ? '{name}, read and write' : '{name}, read only',
              { name: created.name },
            )}
            value={created.key}
          />
          <CodeBlock
            label={t('Try it in a terminal')}
            code={`export ${KEY_VARIABLE}="${created.key}"\ncurl "${config.apiBaseUrl}/v1/workouts?limit=1" \\\n  -H "Authorization: Bearer $${KEY_VARIABLE}"`}
          />
        </div>
      )}
    </Modal>
  );
}
