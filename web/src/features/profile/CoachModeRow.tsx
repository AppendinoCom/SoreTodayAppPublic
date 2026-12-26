import { useQueryClient } from '@tanstack/react-query';
import { GraduationCap } from 'lucide-react';
import { useCoachProfile, coachingKeys } from '../../coaching/useCoaching';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { SettingsRow, SwitchRow } from '../../ui/SettingsKit';
import { t, tc } from '../../text/text';

/** The synced setting behind "I'm a coach" (docs/adr/0005-coach-features.md). */
export const COACH_MODE_KEY = 'coaching.coachMode';

/**
 * "I'm a coach": shows the coach side of Coaching (clients, invites, the overview). A lifter with
 * clients is a coach whatever the switch says, so it stays on until the last client leaves.
 */
export function CoachModeRow() {
  const { raw, update } = usePreferences();
  const profile = useCoachProfile();
  const queryClient = useQueryClient();
  const clients = profile.data?.clients ?? 0;
  const title = t("I'm a coach");
  if (clients > 0) {
    return (
      <SettingsRow
        icon={GraduationCap}
        tone="ac"
        title={title}
        subtitle={t(
          'On while you coach {clients, plural, one{{clients} client} other{{clients} clients}}',
          { clients },
        )}
        value={tc('switch', 'On')}
        trailing={null}
      />
    );
  }
  return (
    <SwitchRow
      icon={GraduationCap}
      tone="ac"
      title={title}
      subtitle={t('Shows clients, invite links and the client overview in Coaching')}
      checked={raw[COACH_MODE_KEY] === true}
      onChange={(on) =>
        void update({ [COACH_MODE_KEY]: on }).then(() =>
          queryClient.invalidateQueries({ queryKey: coachingKeys.profile }),
        )
      }
    />
  );
}
