import { focusWrites, type FocusChoice } from '../../prefs/FocusChoices';
import type { SettingChanges } from '../../prefs/PreferencesProvider';
import { SETUP_KEY } from '../../start/gettingStarted';

/** The app marks the guide to Wellness as seen once the focus was asked. */
const GUIDE_SEEN = 'wellnessGuideSeen';

/** What the answer about the focus writes, as in the app (`focusAnswerWrites`). */
export const focusAnswerWrites = (choice: FocusChoice): SettingChanges => ({
  ...focusWrites(choice),
  [GUIDE_SEEN]: true,
});

/** What ends the first start on every device; `null` forgets the step it was at. */
export const finishWrites = (changes: SettingChanges = {}): SettingChanges => ({
  ...changes,
  [SETUP_KEY.completed]: true,
  [SETUP_KEY.step]: null,
});
