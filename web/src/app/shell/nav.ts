import type { HostedPage } from '../../hosting/hosted-web';
import type { AppTab } from '../../prefs/appPrefs';
import type { AnyIcon } from '../../ui/drawnIcon';
import {
  BodyIcon,
  CoachingIcon,
  ConnectIcon,
  DeveloperIcon,
  ExercisesIcon,
  HistoryIcon,
  HomeIcon,
  PlanIcon,
  ProgramsIcon,
  ProgressIcon,
  RoutinesIcon,
  SharedIcon,
  WellnessIcon,
} from './navIcons';
import { t, tc } from '../../text/text';

export type NavId =
  | 'home'
  | 'plan'
  | 'programs'
  | 'routines'
  | 'history'
  | 'progress'
  | 'exercises'
  | 'body'
  | 'wellness'
  | 'coaching'
  | 'shared'
  | 'connect'
  | 'developers'
  | 'settings'
  | 'sync'
  // A page of the hosted web goes by its address.
  | HostedPage['path'];

export interface NavItem {
  id: NavId;
  label: string;
  to: string;
  icon: AnyIcon;
  /** Unread things behind the item. */
  count?: number;
  /** Other words the command palette finds it by. */
  keywords?: string;
}

export interface NavGroup {
  label: string;
  items: NavItem[];
}

export interface NavContext {
  /** The areas the app's focus shows (`visibleTabs`), or the client mode's. */
  tabs: readonly AppTab[];
  /** A coach acting for a client sees only the client's training. */
  clientMode: boolean;
  /** "I'm a coach" is on, or the lifter has clients. */
  coachMode: boolean;
  unread: number;
  /** The pages only the hosted web has. */
  hosted: readonly HostedPage[];
}

function trainItems({ tabs }: NavContext): NavItem[] {
  const home: NavItem = { id: 'home', label: t('Home'), to: '/', icon: HomeIcon };
  if (!tabs.includes('workouts')) return [home];
  return [
    home,
    { id: 'plan', label: t('Weekly plan'), to: '/workouts/plan', icon: PlanIcon },
    { id: 'programs', label: t('Programs'), to: '/workouts/programs', icon: ProgramsIcon },
    { id: 'routines', label: t('Routines'), to: '/workouts/routines', icon: RoutinesIcon },
  ];
}

function reviewItems({ tabs, clientMode }: NavContext): NavItem[] {
  const items: NavItem[] = [];
  if (tabs.includes('progress')) {
    items.push(
      { id: 'history', label: t('History'), to: '/progress?view=history', icon: HistoryIcon },
      { id: 'progress', label: t('Progress'), to: '/progress', icon: ProgressIcon },
      {
        id: 'exercises',
        label: t('Exercises'),
        to: '/progress?view=exercises',
        icon: ExercisesIcon,
      },
    );
  }
  if (!clientMode) items.push({ id: 'body', label: t('Body'), to: '/body', icon: BodyIcon });
  if (tabs.includes('wellness'))
    items.push({ id: 'wellness', label: t('Wellness'), to: '/wellness', icon: WellnessIcon });
  return items;
}

function coachItems({ tabs, clientMode, coachMode, unread }: NavContext): NavItem[] {
  if (clientMode) return [];
  const coaching: NavItem = {
    id: 'coaching',
    label: coachMode ? t('Clients') : t('Coaching'),
    to: '/coaching',
    icon: CoachingIcon,
    ...(unread > 0 && { count: unread }),
  };
  if (!tabs.includes('workouts')) return [coaching];
  return [coaching, { id: 'shared', label: t('Shared'), to: '/workouts/shared', icon: SharedIcon }];
}

const hostedItems = (pages: readonly HostedPage[]): NavItem[] =>
  pages.flatMap(({ path, menu }) =>
    menu
      ? [{ id: path, to: path, label: menu.label, icon: menu.icon, keywords: menu.keywords }]
      : [],
  );

/** The account's own doors to the outside; a coach acting for a client has none to open. */
function connectItems({ clientMode, hosted }: NavContext): NavItem[] {
  if (clientMode) return [];
  return [
    {
      id: 'connect',
      label: t('Connect AI'),
      to: '/connect',
      icon: ConnectIcon,
      keywords: t('mcp claude chatgpt cursor codex gemini grok assistant'),
    },
    {
      id: 'developers',
      label: t('Developer'),
      to: '/developers',
      icon: DeveloperIcon,
      keywords: t('api keys rest reference openapi'),
    },
    ...hostedItems(hosted),
  ];
}

/** The sidebar's groups for what this account shows; an empty group is left out. */
export function navGroups(context: NavContext): NavGroup[] {
  return [
    { label: tc('navigation', 'Train'), items: trainItems(context) },
    { label: tc('navigation', 'Review'), items: reviewItems(context) },
    { label: tc('navigation', 'Coach'), items: coachItems(context) },
    { label: tc('navigation', 'Connect'), items: connectItems(context) },
  ].filter((group) => group.items.length > 0);
}

/** Longest first where one path begins another. */
const PATHS: readonly (readonly [string, NavId | null])[] = [
  // Put together for the day: neither a program nor a routine.
  ['/workouts/smart', null],
  ['/workouts/cardio', null],
  ['/workouts/plan', 'plan'],
  ['/workouts/routines', 'routines'],
  ['/workouts/shared', 'shared'],
  ['/workouts', 'programs'],
  ['/progress/history', 'history'],
  ['/progress/exercises', 'exercises'],
  ['/progress', 'progress'],
  ['/body', 'body'],
  ['/wellness', 'wellness'],
  ['/coaching', 'coaching'],
  ['/invite', 'coaching'],
  ['/connect', 'connect'],
  ['/developers', 'developers'],
  ['/profile/sync', 'sync'],
  ['/profile', 'settings'],
];

/** The item the address belongs to; null when none does. */
export function activeNavId(
  pathname: string,
  search: string,
  hosted: readonly HostedPage[] = [],
): NavId | null {
  if (pathname === '/') return 'home';
  if (pathname === '/progress') {
    const view = new URLSearchParams(search).get('view');
    if (view === 'history' || view === 'exercises') return view;
  }
  const hit = PATHS.find(([path]) => pathname === path || pathname.startsWith(`${path}/`));
  return hit?.[1] ?? hosted.find(({ path, menu }) => menu && path === pathname)?.path ?? null;
}
