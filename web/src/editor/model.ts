/** Loose documents of the app's plan model (docs/DOMAIN_MODEL.md). Unknown fields are kept. */
export type Loose = Record<string, unknown>;

export interface PlannedSet extends Loose {
  type?: string;
  reps?: string;
  rir?: number | null;
  /** The load as a share of a one-rep max, in percent: `75`, `75-80` (`percent.ts`). */
  percent?: string;
  rest?: number;
  intensity?: string;
  weightChange?: string;
  holdSeconds?: number;
  holdPosition?: string;
  rom?: string;
  tempo?: string;
  allowExtraSets?: boolean;
  positionChange?: string;
  technique?: string;
  seconds?: number;
  meters?: number;
  x?: number;
}

export interface SlotDocument extends Loose {
  id: string;
  exercise?: string;
  warmups?: PlannedSet[];
  sets?: PlannedSet[];
  extensions?: PlannedSet[];
  note?: string;
  restNote?: string;
  input?: string;
  superset?: string;
  supersetRest?: number;
  subs?: string[];
  weeks?: number[];
  progression?: string;
  technique?: string;
  choices?: Loose;
  /** The exercise whose maximum the `percent` of the sets counts from; its own when left out. */
  percentOf?: string;
}

export interface RoutineDocument extends Loose {
  id: string;
  name: string;
  slots?: SlotDocument[];
  progression?: string;
  effort?: string;
  /** The lifter's note, shown at the top of each workout of the routine. */
  note?: string;
}

export type WeekKind = 'normal' | 'intro' | 'deload';

export interface ProgramWeekDocument extends Loose {
  label?: string | null;
  note?: string | null;
  kind?: WeekKind;
  dayNames?: Record<string, string>;
  order?: Record<string, string[]>;
  patches?: Record<string, Loose>;
}

export interface ProgramDocument extends Loose {
  id: string;
  name: string;
  shortDescription?: string;
  description?: string;
  /** The author's own mark of an edition, "2.1"; the app only shows it. */
  version?: string;
  days: RoutineDocument[];
  weeks?: ProgramWeekDocument[];
  effort?: string;
  /** Of an open draft only: which week is which, see `weekKeys.ts`. */
  weekKeys?: string[];
}

export const SET_TYPES = [
  'working',
  'warmup',
  'drop',
  'partial',
  'hold',
  'myoRep',
  'extension',
] as const;
export const INTENSITY_TYPES = ['drop', 'partial', 'hold', 'myoRep', 'extension'] as const;
export const INPUT_MODES = ['numeric', 'time', 'text', 'distance', 'choice'] as const;

export const isIntensityType = (type: string): boolean => type !== 'warmup' && type !== 'working';

export const newId = (): string => crypto.randomUUID();
