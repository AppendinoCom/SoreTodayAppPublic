import { drawnIcon, SOLID } from '../../ui/drawnIcon';

// The navigation's icons; those of the settings are in features/profile/settingsIcons.tsx.

/** A house with a kettlebell in it. */
export const HomeIcon = drawnIcon(
  'Home',
  <>
    <path d="M3 8.5 10 2.75l7 5.75v6.75A1.75 1.75 0 0 1 15.25 17H4.75A1.75 1.75 0 0 1 3 15.25Z" />
    <path d="M8.5 10.9 8.1 9a.9.9 0 0 1 .9-1.1h2a.9.9 0 0 1 .9 1.1l-.4 1.9" strokeWidth={1.25} />
    <path {...SOLID} d="M10 9.7a2.9 2.9 0 0 1 1.7 5.2H8.3A2.9 2.9 0 0 1 10 9.7Z" />
  </>,
);

/** A calendar page with a barbell on it. */
export const PlanIcon = drawnIcon(
  'Plan',
  <>
    <rect x="3" y="4.25" width="14" height="12.75" rx="2.25" />
    <path d="M6.75 2.5v3M13.25 2.5v3M5.75 11h8.5" />
    <path d="M7.75 9v4M12.25 9v4" strokeWidth={2} />
  </>,
);

/** A machine's weight stack, the pin in the plate that is on. */
export const ProgramsIcon = drawnIcon(
  'Programs',
  <>
    <path d="M9 2v2.75" />
    <rect x="2.5" y="4.75" width="13" height="3.25" rx="1" />
    <rect x="2.5" y="13.75" width="13" height="3.25" rx="1" />
    <rect {...SOLID} x="1.75" y="9.4" width="14.5" height="3" rx="1.2" />
    <path d="M16 10.9h2.5" />
  </>,
);

/** A barbell at the head of a list. */
export const RoutinesIcon = drawnIcon(
  'Routines',
  <>
    <path d="M2.5 5.25h15" />
    <path d="M5.5 2.9v4.7M14.5 2.9v4.7" strokeWidth={2} />
    <path d="M8 11.75h8.5M8 16.25h5.5" />
    <circle {...SOLID} cx="4.4" cy="11.75" r="1.2" />
    <circle {...SOLID} cx="4.4" cy="16.25" r="1.2" />
  </>,
);

/** The tally on the gym's board: a stroke for each workout done. */
export const HistoryIcon = drawnIcon(
  'History',
  <>
    <path d="M4.25 3.75v12.5M8 3.75v12.5M12 3.75v12.5M15.75 3.75v12.5" />
    <path d="M2 13.75 18 6.25" strokeWidth={2.2} />
  </>,
);

/** A rising line that ends in a plate. */
export const ProgressIcon = drawnIcon(
  'Progress',
  <>
    <path d="m2.5 16.25 4.25-5 3.25 2.5 2.25-3.5" />
    <circle cx="14" cy="6.25" r="3.75" />
    <circle {...SOLID} cx="14" cy="6.25" r="1.4" />
  </>,
);

/** A lifter with the bar overhead. */
export const ExercisesIcon = drawnIcon(
  'Exercises',
  <>
    <path d="M2 4.5h16" />
    <path d="M4 2.4v4.2M16 2.4v4.2" strokeWidth={2} />
    <path d="M6.8 4.5v4.2a2 2 0 0 0 2 2h2.4a2 2 0 0 0 2-2V4.5M10 10.7v3L7.3 17.5M10 13.7l2.7 3.8" />
    <circle {...SOLID} cx="10" cy="7.6" r="1.6" />
  </>,
);

/** A lifter with the tape around the waist. */
export const BodyIcon = drawnIcon(
  'Body',
  <>
    <path d="M3.5 12.25V10.5a2.75 2.75 0 0 1 2.75-2.75h7.5a2.75 2.75 0 0 1 2.75 2.75v1.75M6.75 11v6.5M13.25 11v6.5" />
    <circle {...SOLID} cx="10" cy="3.9" r="1.9" />
    <path {...SOLID} d="M6.75 12.5h6.5V15h-6.5z" />
  </>,
);

/** The readiness ring around a night's sleep. */
export const WellnessIcon = drawnIcon(
  'Wellness',
  <>
    <path d="M5.05 15.45a7 7 0 1 1 9.9 0" />
    <path {...SOLID} d="M10.7 6.6a4 4 0 1 0 3.2 5.7 3.7 3.7 0 0 1-3.2-5.7Z" />
  </>,
);

/** The coach's whistle. */
export const CoachingIcon = drawnIcon(
  'Coaching',
  <>
    <path d="M7.5 7.25h9.75v3.25l-4.9 1.1A4.9 4.9 0 1 1 7.5 7.25Z" />
    <path d="M7.5 2.5v1.75M11.3 3l-.7 1.5M3.7 3l.7 1.5" />
    <circle {...SOLID} cx="7.5" cy="12.1" r="1.8" />
  </>,
);

/** One bar, two lifters. */
export const SharedIcon = drawnIcon(
  'Shared',
  <>
    <path d="M2 4.5h16" />
    <path d="M4 2.4v4.2M16 2.4v4.2" strokeWidth={2} />
    <path d="M3.25 17v-1a2.6 2.6 0 0 1 5.2 0v1M11.55 17v-1a2.6 2.6 0 0 1 5.2 0v1" />
    <circle {...SOLID} cx="5.85" cy="9.7" r="1.7" />
    <circle {...SOLID} cx="14.15" cy="9.7" r="1.7" />
  </>,
);

/** The brand's flame in a speech bubble. */
export const ConnectIcon = drawnIcon(
  'Connect',
  <>
    <path d="M5.25 2.75h9.5A2.25 2.25 0 0 1 17 5v7a2.25 2.25 0 0 1-2.25 2.25H10L6.25 17.5v-3.25h-1A2.25 2.25 0 0 1 3 12V5a2.25 2.25 0 0 1 2.25-2.25Z" />
    <path
      {...SOLID}
      d="M10.5 4.8c0 1.6 2.3 2.4 2.3 4.5a2.8 2.8 0 0 1-5.6 0c0-1 .4-1.7.9-2.3.1.6.4 1 .8 1.2-.1-1.4.5-2.7 1.6-3.4Z"
    />
  </>,
);

/** Code brackets with a dumbbell for the slash. */
export const DeveloperIcon = drawnIcon(
  'Developer',
  <>
    <path d="M5.25 6 1.75 10l3.5 4M14.75 6l3.5 4-3.5 4" />
    <g transform="rotate(-65 10 10)">
      <path d="M7 10h6" />
      <path d="M6.5 8.3v3.4M13.5 8.3v3.4" strokeWidth={2.2} />
    </g>
  </>,
);

/** Two bars, a plate slid along each. */
export const SettingsIcon = drawnIcon(
  'Settings',
  <>
    <path d="M2.5 6h15M2.5 14h15" />
    <rect {...SOLID} x="11.5" y="2.75" width="2.8" height="6.5" rx="1.1" />
    <rect {...SOLID} x="5.7" y="10.75" width="2.8" height="6.5" rx="1.1" />
  </>,
);

/** A plate going round between the devices. */
export const SyncIcon = drawnIcon(
  'Sync',
  <>
    <path d="M3.2 8.5a7 7 0 0 1 12.6-2.3l.95 1.05M16.8 11.5a7 7 0 0 1-12.6 2.3l-.95-1.05" />
    <path d="M16.9 3.5v3.75h-3.75M3.1 16.5v-3.75h3.75" />
    <circle {...SOLID} cx="10" cy="10" r="2.4" />
  </>,
);
