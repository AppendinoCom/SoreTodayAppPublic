import { t } from '../../text/text';

/** Questions to begin with; each uses tools the MCP server really has. */
export const OWN_PROMPTS = [
  t('How did my training go in the last 8 weeks, and what stands out?'),
  t('What should I train today? I have 45 minutes.'),
  t('Write me an 8-week upper/lower program, 4 days a week, with a deload in week 4.'),
  t(
    'My shoulder hurts on overhead presses. Suggest swaps in my program and change the ones I pick.',
  ),
  t('I ran 5 km in 28 minutes this morning. Log it.'),
];

export const COACH_PROMPTS = [
  t('Which of my clients missed a session this week?'),
  t(
    'Go through the last four weeks of one of my clients and tell me what to change in their program.',
  ),
  t('Give my upper/lower program to three clients and start it for them on Monday.'),
  t('Write my client a note for Friday: keep the squats light.'),
];
