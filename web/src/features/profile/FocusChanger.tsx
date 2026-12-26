import { useEffect, useState } from 'react';
import { FocusChoices, focusWrites, type FocusChoice } from '../../prefs/FocusChoices';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

function useFocusChoice(open: boolean, onClose: () => void) {
  const { prefs, update } = usePreferences();
  const from: FocusChoice = {
    focus: prefs.focus,
    wellness: prefs.focus === 'wellness' ? true : prefs.wellnessEnabled,
  };
  const [choice, setChoice] = useState<FocusChoice>(from);
  const [confirmOpen, setConfirmOpen] = useState(false);
  useEffect(() => {
    if (!open) return;
    setChoice({
      focus: prefs.focus,
      wellness: prefs.focus === 'wellness' ? true : prefs.wellnessEnabled,
    });
    setConfirmOpen(false);
  }, [open, prefs.focus, prefs.wellnessEnabled]);
  const changed = choice.focus !== from.focus || choice.wellness !== from.wellness;
  const apply = () => {
    void update(focusWrites(choice));
    setConfirmOpen(false);
    onClose();
  };
  const submit = () => {
    if (choice.focus === 'wellness' && from.focus !== 'wellness') setConfirmOpen(true);
    else apply();
  };
  return { from, choice, setChoice, changed, confirmOpen, setConfirmOpen, apply, submit };
}

export function FocusDialog({ open, onClose }: { open: boolean; onClose: () => void }) {
  const state = useFocusChoice(open, onClose);
  return (
    <>
      <Modal
        open={open}
        title={t('App focus')}
        subtitle={t('What is this app for? The focus changes what you see, never what is kept.')}
        onClose={onClose}
        footer={
          <>
            <button type="button" className="btn btn-secondary" onClick={onClose}>
              {t('Cancel')}
            </button>
            <button
              type="button"
              className="btn btn-primary"
              disabled={!state.changed}
              onClick={state.submit}
            >
              {t('Switch')}
            </button>
          </>
        }
      >
        <FocusChoices
          choice={state.choice}
          from={state.from}
          onPick={(focus) => state.setChoice((current) => ({ ...current, focus }))}
          onWellness={(wellness) => state.setChoice((current) => ({ ...current, wellness }))}
        />
      </Modal>
      <ConfirmDialog
        open={state.confirmOpen}
        title={t('Switch to Wellness?')}
        body={t(
          'The Workouts and Progress tabs will be hidden. Your workouts, routines, programs and history stay saved and keep syncing. Switch back any time and everything is where you left it. Nothing is deleted.',
        )}
        confirmLabel={t('Switch')}
        onCancel={() => state.setConfirmOpen(false)}
        onConfirm={state.apply}
      />
    </>
  );
}
