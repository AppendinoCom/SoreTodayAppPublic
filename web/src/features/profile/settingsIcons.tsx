import { drawnIcon, SOLID } from '../../ui/drawnIcon';

// The sections of the settings the navigation has no icon for (app/shell/navIcons.tsx).

/** The gym's member card. */
export const AccountIcon = drawnIcon(
  'Account',
  <>
    <rect x="2.25" y="4" width="15.5" height="12" rx="2.25" />
    <path d="M4.75 13.1a2.4 2.4 0 0 1 4.5 0M12 8.25h2.75M12 11.75h2.75" />
    <circle {...SOLID} cx="7" cy="8.4" r="1.75" />
  </>,
);

/** The goal: a dart in a target with a plate at its middle. */
export const TrainingProfileIcon = drawnIcon(
  'TrainingProfile',
  <>
    <circle cx="9.25" cy="10.75" r="6.75" />
    <path d="M9.25 10.75 17 3M14.4 2.75v2.85h2.85" />
    <circle {...SOLID} cx="9.25" cy="10.75" r="2.6" />
  </>,
);

/** The dial of a scale. */
export const UnitsIcon = drawnIcon(
  'Units',
  <>
    <path d="M2.25 14.5a7.75 7.75 0 0 1 15.5 0ZM10 6.75v1.4M4.9 9.2l1 1" />
    <path d="m10 13.5 2.9-3.5" strokeWidth={2.2} />
  </>,
);

/** A calendar page with one week on it. */
export const WeeksIcon = drawnIcon(
  'Weeks',
  <>
    <rect x="3" y="4.25" width="14" height="12.75" rx="2.25" />
    <path d="M6.75 2.5v3M13.25 2.5v3M6.25 14.1h.01M10 14.1h.01" />
    <rect {...SOLID} x="5.25" y="8.6" width="9.5" height="2.9" rx="1.2" />
  </>,
);

/** A rack with a loaded bar in it. */
export const GymIcon = drawnIcon(
  'Gym',
  <>
    <path d="M5.75 17.25V2.75h8.5v14.5M3.75 17.25h4M12.25 17.25h4M1.25 8.75h17.5" />
    <path d="M3 5.9v5.7M17 5.9v5.7" strokeWidth={2.2} />
  </>,
);

/** A runner on the treadmill. */
export const CardioIcon = drawnIcon(
  'Cardio',
  <>
    <path d="M12.5 5.5h3l1.75 10" />
    <path d="M8.6 5.8 7.9 9l2 1.6-.6 2.6M7.9 9l-1.5 2.1-2.6.2M5 7.6l3.6-1.8 1.4 1.9 2 .3" />
    <circle {...SOLID} cx="9" cy="2.9" r="1.6" />
    <path {...SOLID} d="M2.9 14.6h14.2a1.4 1.4 0 0 1 0 2.8H2.9a1.4 1.4 0 0 1 0-2.8Z" />
  </>,
);

/** A phone with the rest running down on it. */
export const PhoneIcon = drawnIcon(
  'Phone',
  <>
    <rect x="4.75" y="2" width="10.5" height="16" rx="2.25" />
    <path d="M9 15.25h2" />
    <path {...SOLID} d="M10 5.4a3.2 3.2 0 1 1-3.2 3.2H10Z" />
  </>,
);

/** One way in and one way out, over a plate. */
export const DataIcon = drawnIcon(
  'Data',
  <>
    <path d="M6.25 2.5v7.2M3.75 7.2l2.5 2.5 2.5-2.5M13.75 9.7V2.5M11.25 5l2.5-2.5 2.5 2.5" />
    <rect {...SOLID} x="2.25" y="12.6" width="15.5" height="4.4" rx="1.4" />
  </>,
);

/** A plate in the bin. */
export const DeleteIcon = drawnIcon(
  'Delete',
  <>
    <path d="M2.5 5.25h15M8 5V3.6c0-.6.5-1.1 1.1-1.1h1.8c.6 0 1.1.5 1.1 1.1V5" />
    <path d="m5 8.25.6 7.6c.07.93.85 1.65 1.8 1.65h5.2c.95 0 1.73-.72 1.8-1.65l.6-7.6" />
    <circle {...SOLID} cx="10" cy="11.9" r="2.2" />
  </>,
);
