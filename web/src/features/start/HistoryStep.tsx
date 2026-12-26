import type { ReactNode } from 'react';
import { SETUP_KEY } from '../../start/gettingStarted';
import { placeOf } from './QuestionSteps';
import { OptionList, OptionRow, StepPage } from './SetupFrame';
import type { Setup } from './useSetup';
import { t } from '../../text/text';

/** The import of the data feature: calls `onDone` once the history is in. */
export type SetupImporter = (props: { onDone: () => void; children: ReactNode }) => ReactNode;

/** "Bring your history": an app to import from, or a fresh start. The import keeps its own answer. */
export function HistoryStep({ setup, Importer }: { setup: Setup; Importer: SetupImporter }) {
  const { next } = setup;
  if (!next) return null;
  return (
    <StepPage
      {...placeOf(setup)}
      title={t('Bring your history')}
      hint={t(
        'Coming from another app? Bring your workouts along, so your records and progress carry over.',
      )}
      onSkip={() => next()}
    >
      <Importer onDone={() => next()}>
        <OptionList>
          <OptionRow
            label={t("I'm starting fresh")}
            hint={t('Nothing to bring. Your log starts with your first workout.')}
            onSelect={() => next({ [SETUP_KEY.history]: 'fresh' })}
          />
        </OptionList>
      </Importer>
    </StepPage>
  );
}
