import { phrase } from '../text/text';

/** The sentences of the plan check as the server writes them (api/src/engine/plan-check). */

export const CHECK_NAMES = [
  phrase('Main lifts'),
  phrase('Weekly sets'),
  phrase('Training days per muscle'),
  phrase('Movement patterns'),
  phrase('Push and pull'),
  phrase('Legs: knees and hips'),
  phrase('Rep ranges'),
  phrase('Days in a row'),
  phrase('Sets per muscle per session'),
  phrase('Session size'),
  phrase('Session time'),
  phrase('Progression'),
  phrase('Lighter weeks'),
  phrase('Effort targets'),
];

/** The longer ones first: a shorter one may be the start of another. */
export const TITLES = [
  phrase('No heavy sets on the big lifts'),
  phrase('No effort targets'),
  phrase('Every week is the same'),
  phrase('No {movement}'),
  phrase('{share}% of sets are 1–5 reps'),
  phrase('{share}% heavy sets on the big lifts'),
  phrase('{weeks} weeks without a lighter week'),
  phrase('Week {week} is barely lighter'),
  phrase('Push {push} · pull {pull} a week'),
  phrase('Knees {quad} · hips {hinge} a week'),
  phrase('{lift}: {sets} on {days} a week'),
  phrase('{muscle}: {sets} a week'),
  phrase('{muscle}: {days} a week'),
  phrase('{muscle}: {sets} on {day}'),
  phrase('{muscle} on {day}, two days in a row'),
  phrase('{muscle} on {day} and {nextDay}'),
  phrase('{day}: about {minutes}'),
  phrase('{day}: {sets}'),
];

export const REASONS = [
  phrase('Nothing to change here.'),
  phrase('To get stronger at a lift, the plan needs to practise it.'),
  phrase('Strength rises with about {sets} a week of the lift, spread over {days} or more.'),
  phrase('Nothing in the plan trains it directly.'),
  phrase(
    'Above the {min}–{max} sets a week that suit your goal. More rarely adds growth and costs recovery.',
  ),
  phrase(
    'Below the {min}–{max} sets a week that suit your goal. Growth keeps rising with weekly sets up to about there.',
  ),
  phrase('Spread over at least {days} a week, the same sets count for more.'),
  phrase('A plan that covers the basic movements trains the body evenly.'),
  phrase('A common guideline is about as much pulling as pushing.'),
  phrase(
    'A common guideline keeps hip work (hinges, leg curls) close to knee work (squats, lunges, leg extensions).',
  ),
  phrase(
    'For your goal most sets do best at 6 reps or more. Very heavy sets cost more recovery for the same growth.',
  ),
  phrase(
    'Strength grows most from practising heavy sets of 1–5 reps on the lifts you want to get stronger at.',
  ),
  phrase('{sets} and {nextSets} on days in a row leave it little time to recover.'),
  phrase('Past about {sets} for one muscle in a session, more sets add little.'),
  phrase('Past about {sets} in a session, focus and effort fade in the last ones.'),
  phrase('Longer than the {minutes} you have for a session.'),
  phrase(
    'Nothing changes from week to week and no progression rule is set, so the plan never says when to add weight or reps.',
  ),
  phrase('A lighter week now and then lets fatigue clear, so the hard weeks keep paying off.'),
  phrase("It keeps {share}% of a normal week's sets at the same effort."),
  phrase("No set says how hard to go, so the weeks can't say when to push and when to ease off."),
];

export const FIXES = [
  phrase('Add a squat, leg press or lunge.'),
  phrase('Add a Romanian deadlift, hip thrust or back extension.'),
  phrase('Add a bench press, push-up or chest press.'),
  phrase('Add an overhead press.'),
  phrase('Add a row.'),
  phrase('Add a pull-up or pulldown.'),
  phrase('Add a squat or a close variation.'),
  phrase('Add a bench press or a close variation.'),
  phrase('Add a deadlift or a close variation.'),
  phrase('Add an overhead press or a close variation.'),
  phrase('Make some sets of the big lifts heavy: 1–5 reps.'),
  phrase('Move some sets to 6–12 reps.'),
  phrase('Add some lighter sets of 13–20 reps.'),
  phrase('Set a progression rule, or make later weeks a little harder.'),
  phrase('Set reps in reserve on the main work sets.'),
  phrase('Plan a lighter week about every {weeks} weeks.'),
  phrase('In week {week}, cut sets by about a third or stop further from failure.'),
  phrase('Add about {sets} of presses or push-ups a week.'),
  phrase('Add about {sets} of rows or pulldowns a week.'),
  phrase('Add about {sets} of squats, lunges or leg extensions a week.'),
  phrase('Add about {sets} of hinges or leg curls a week.'),
  phrase('Add about {sets} for {muscle} a week.'),
  phrase('Take out about {sets} for {muscle} a week.'),
  phrase('Move about {sets} for {muscle} from {day} to another day.'),
  phrase(
    'Put a rest day between one {day} and the next, or move the {muscle} work off one of them.',
  ),
  phrase('Put a rest day between {day} and {nextDay}, or move the {muscle} work off one of them.'),
  phrase('Trim about {sets} from {day}, or split it over two days.'),
  phrase('Trim about {minutes} from {day}: fewer sets or shorter rests.'),
  phrase('Build {exercise} up to about {sets} a week.'),
  phrase('Train {muscle} on {days} a week: move some of its sets to another day.'),
  phrase('Train {exercise} on {days} a week.'),
];

export const WEEKS = [
  phrase('In every week'),
  phrase('In week {week}'),
  phrase('In weeks {weeks}'),
];
