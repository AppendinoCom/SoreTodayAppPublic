import { todayString } from '../../lib/format';
import { EmptyState } from '../../ui/States';
import { CheckInSection } from './day/CheckInSection';
import { t } from '../../text/text';

/** For an account whose phone never sent a day. */
export const NothingYet = () => (
  <div className="space-y-6">
    <EmptyState
      title={t('No wellness data yet')}
      body={t(
        'Turn on Wellness on the phone and connect a health store or check in each morning. Your phone sends the numbers here.',
      )}
    />
    <CheckInSection date={todayString()} day={undefined} />
  </div>
);
