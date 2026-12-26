import { useIsFetching } from '@tanstack/react-query';
import { Search } from 'lucide-react';
import { useEffect, useRef, useState, type ReactNode } from 'react';
import { Navigate, NavLink, useParams } from 'react-router-dom';
import { GymsSection } from '../../gyms/GymsSection';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { cn } from '../../ui/cn';
import { PageHeader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { AccountSettings } from './AccountSettings';
import { BodySettings } from './BodySettings';
import { CardioSettings } from './CardioSettings';
import { ExercisePreferencesCard } from './ExercisePreferencesCard';
import { PhoneSettings } from './PhoneSettings';
import { ProfileCard } from './ProfileCard';
import {
  SECTION_GROUP_LABEL,
  searchSections,
  sectionOf,
  visibleSections,
  type SectionHit,
  type SettingsSection,
  type SettingsSectionId,
} from './settingsSections';
import { WellnessSettings } from './WellnessSettings';
import { PlatesSection, UnitsSection, WeekPlannerSection, WorkoutSection } from './WorkoutSettings';
import { t } from '../../text/text';

/** The sections about the server and the lifter's data as a whole, which other features own. */
export type ServerSections = Record<'sync' | 'data' | 'delete', ReactNode>;

export type OwnSectionId = Exclude<SettingsSectionId, keyof ServerSections>;

/** A section of the settings this feature draws itself. */
export function OwnSection({ id }: { id: OwnSectionId }) {
  const workouts = usePreferences().prefs.focus === 'workouts';
  const sections: Record<OwnSectionId, ReactNode> = {
    account: <AccountSettings />,
    profile: (
      <div className="space-y-5">
        <ProfileCard />
        <ExercisePreferencesCard />
      </div>
    ),
    units: <UnitsSection />,
    training: (
      <>
        {workouts && <WorkoutSection />}
        <WeekPlannerSection />
      </>
    ),
    gym: (
      <>
        <GymsSection />
        <PlatesSection />
      </>
    ),
    cardio: <CardioSettings />,
    body: <BodySettings />,
    wellness: <WellnessSettings />,
    phone: <PhoneSettings />,
  };
  return <>{sections[id]}</>;
}

const isServer = (id: SettingsSectionId): id is keyof ServerSections =>
  id === 'sync' || id === 'data' || id === 'delete';

function SectionLink({ hit, first }: { hit: SectionHit; first: boolean }) {
  const { section, matches } = hit;
  const Icon = section.icon;
  return (
    <li>
      <NavLink
        to={first ? '/profile' : `/profile/${section.id}`}
        end
        className={({ isActive }) =>
          cn(
            'flex items-start gap-2 rounded-[7px] px-[9px] py-1.5 text-[13.5px] font-medium transition-colors',
            isActive
              ? 'bg-raised text-tx ring-1 ring-line'
              : 'text-mu hover:bg-hover hover:text-tx',
          )
        }
      >
        <Icon size={18} className="mt-px shrink-0" />
        <span className="min-w-0 flex-1">
          <span className="block truncate">{section.label}</span>
          {matches.length > 0 && (
            <span className="block truncate text-xs font-normal text-mu">{matches.join(', ')}</span>
          )}
        </span>
      </NavLink>
    </li>
  );
}

function SectionList({ sections }: { sections: readonly SettingsSection[] }) {
  const [text, setText] = useState('');
  const hits = searchSections(sections, text);
  const groups = [...new Set(hits.map((hit) => hit.section.group))];
  return (
    <nav aria-label={t('Settings sections')} className="lg:sticky lg:top-[77px]">
      <label className="relative mb-1 block">
        <span className="sr-only">{t('Find a setting')}</span>
        <Search
          size={14}
          className="pointer-events-none absolute left-2.5 top-1/2 -translate-y-1/2 text-mu"
          aria-hidden
        />
        <input
          type="search"
          className="field pl-8"
          placeholder={t('Find a setting')}
          value={text}
          onChange={(event) => setText(event.target.value)}
        />
      </label>
      {hits.length === 0 && <p className="px-[9px] py-3 text-[13px] text-mu">{t('No matches')}</p>}
      {groups.map((group) => (
        <div key={group}>
          <p className="px-[9px] pb-1 pt-3 text-th text-mu">{SECTION_GROUP_LABEL[group]}</p>
          <ul className="space-y-0.5">
            {hits
              .filter((hit) => hit.section.group === group)
              .map((hit) => (
                <SectionLink
                  key={hit.section.id}
                  hit={hit}
                  first={hit.section.id === sections[0]?.id}
                />
              ))}
          </ul>
        </div>
      ))}
    </nav>
  );
}

function TwoPaneSettings({
  sections,
  open,
  server,
}: {
  sections: readonly SettingsSection[];
  open: SettingsSection;
  server: ServerSections;
}) {
  return (
    <>
      <PageHeader title={t('Profile')} desktopTitle={t('Settings')} overline={open.label} />
      <div className="grid grid-cols-[184px_minmax(0,1fr)] gap-x-6 wide:grid-cols-[208px_minmax(0,1fr)] wide:gap-x-10">
        <SectionList sections={sections} />
        <div key={open.id} className="min-h-[60vh] min-w-0 border-l border-line pl-6 wide:pl-10">
          <div className="max-w-[720px]">
            {isServer(open.id) ? server[open.id] : <OwnSection id={open.id} />}
          </div>
        </div>
      </div>
    </>
  );
}

/**
 * Brings the section of the address into view, and once more when the ones above it have loaded
 * and pushed it down.
 */
function useSectionInView(at: SettingsSectionId | null) {
  const target = useRef<HTMLDivElement>(null);
  const settled = useRef<SettingsSectionId | null>(null);
  const isLoading = useIsFetching() > 0;
  useEffect(() => {
    if (at === null || settled.current === at) return;
    target.current?.scrollIntoView();
    if (!isLoading) settled.current = at;
  }, [at, isLoading]);
  return target;
}

/** Below `lg` every section of the app's settings on one page, one under another. */
function StackedSettings({
  sections,
  at,
}: {
  sections: readonly SettingsSection[];
  /** The section the address names; null for the top of the page. */
  at: SettingsSectionId | null;
}) {
  const target = useSectionInView(at);
  return (
    <div className="mx-auto max-w-3xl">
      <PageHeader title={t('Profile')} />
      {sections.map(
        ({ id }) =>
          !isServer(id) && (
            <div key={id} ref={id === at ? target : null} className="mb-5 scroll-mt-20">
              <OwnSection id={id} />
            </div>
          ),
      )}
    </div>
  );
}

/**
 * Settings (the app's Profile). On the desktop a list of sections with a search beside the open
 * one, each with its own address; below `lg` one page, with the server and the lifter's data on
 * pages of their own (`phonePages`).
 */
export function ProfilePage({
  server,
  phonePages,
}: {
  server: ServerSections;
  phonePages: ServerSections;
}) {
  const { section: id } = useParams();
  const { prefs } = usePreferences();
  const desktop = useDesktop();
  const sections = visibleSections(prefs);
  const open = sectionOf(sections, id);
  if (!open) return <Navigate to="/profile" replace />;
  if (desktop) return <TwoPaneSettings sections={sections} open={open} server={server} />;
  if (isServer(open.id)) return phonePages[open.id];
  return <StackedSettings sections={sections} at={id ? open.id : null} />;
}
