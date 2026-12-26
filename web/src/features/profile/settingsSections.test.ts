import { describe, expect, it } from 'vitest';
import { parseAppPrefs } from '../../prefs/appPrefs';
import { phoneSettings } from './phoneGroups';
import {
  searchSections,
  sectionOf,
  SETTINGS_SECTIONS,
  visibleSections,
  type SettingsSectionId,
} from './settingsSections';

const ids = (text: string) => searchSections(SETTINGS_SECTIONS, text).map((hit) => hit.section.id);

describe('settings sections', () => {
  it('leaves training out when the app is about wellness', () => {
    const shown = visibleSections({ focus: 'wellness' }).map((section) => section.id);
    expect(shown).not.toContain('profile' satisfies SettingsSectionId);
    expect(shown).not.toContain('gym' satisfies SettingsSectionId);
    expect(shown).toContain('units' satisfies SettingsSectionId);
    expect(visibleSections({ focus: 'workouts' })).toHaveLength(SETTINGS_SECTIONS.length);
  });

  it('finds a section by its name and by the settings in it', () => {
    expect(ids('')).toHaveLength(SETTINGS_SECTIONS.length);
    expect(ids('rpe')).toEqual(['units']);
    expect(ids('plates')).toEqual(['gym']);
    expect(ids('delete account')).toEqual(['delete']);
    expect(ids('hevy')).toEqual(['data']);
    expect(ids('nothing like it')).toEqual([]);
  });

  it('gives every section an icon of its own', () => {
    const icons = SETTINGS_SECTIONS.map((section) => section.icon);
    expect(new Set(icons).size).toBe(icons.length);
  });

  it('names the settings that matched', () => {
    const [hit] = searchSections(SETTINGS_SECTIONS, 'weight unit');
    expect(hit).toMatchObject({ section: { id: 'units' }, matches: ['Weight unit'] });
  });

  it('opens the first section without a name and none for an unknown one', () => {
    expect(sectionOf(SETTINGS_SECTIONS, undefined)?.id).toBe('account');
    expect(sectionOf(SETTINGS_SECTIONS, 'sync')?.id).toBe('sync');
    expect(sectionOf(SETTINGS_SECTIONS, 'gone')).toBeUndefined();
  });
});

describe('settings of the phone', () => {
  const settingsOf = (raw: Parameters<typeof parseAppPrefs>[0]) =>
    phoneSettings(parseAppPrefs(raw)).flatMap((group) => group.settings);
  const named = (raw: Parameters<typeof parseAppPrefs>[0], title: string) =>
    settingsOf(raw).find((setting) => setting.title === title);

  it('change under the keys of the app where the account knows them', () => {
    const settings = settingsOf({});
    expect(settings.flatMap((setting) => ('key' in setting ? [setting.key] : []))).toEqual([
      ...['timerEnabled', 'timerStyle', 'heartRateSource'],
      ...['heartRatePrimary', 'zoneAlerts', 'phaseHaptics', 'phaseCues'],
    ]);
    expect(named({ timerEnabled: false }, 'Rest timer')).toMatchObject({ on: false });
    expect(named({ timerStyle: 'mini' }, 'Timer style')).toMatchObject({ value: 'mini' });
    expect(named({ zoneAlerts: false }, 'Zone alerts')).toMatchObject({ on: false });
    expect(named({}, 'Sound and vibration')).toMatchObject({ kind: 'phone' });
  });

  it('offer a strap only when the phone has one paired, or when it is chosen already', () => {
    const sources = (raw: Parameters<typeof parseAppPrefs>[0]) => {
      const setting = named(raw, 'Heart rate source');
      return setting?.kind === 'choice' ? setting.options.map((option) => option.value) : [];
    };
    expect(sources({})).toEqual(['automatic', 'watch', 'none']);
    expect(sources({ strapName: 'Polar H10' })).toContain('strap');
    expect(sources({ heartRateSource: 'strap' })).toContain('strap');
  });

  it('are found by the names the page shows', () => {
    const { settings } = SETTINGS_SECTIONS.find((section) => section.id === 'phone')!;
    expect(settingsOf({}).map((setting) => setting.title)).toEqual(settings);
  });

  it('are only those of health for an account without training', () => {
    const groups = phoneSettings(parseAppPrefs({ appFocus: 'wellness' }));
    expect(groups.map((group) => group.label)).toEqual(['Health and reminders']);
  });
});
