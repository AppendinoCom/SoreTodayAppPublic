import {
  ArrowLeftRight,
  Bot,
  Cloud,
  CodeXml,
  Contrast,
  Database,
  Flag,
  LogOut,
  Mail,
  UsersRound,
} from 'lucide-react';
import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useTheme } from '../../app/ThemeProvider';
import { useAuth } from '../../auth/AuthProvider';
import { useSignOut } from '../../auth/useSignOut';
import { hostedWeb } from '../../hosted';
import { useAccountPage } from '../../instance/useAccountPage';
import { formatDateTime } from '../../lib/format';
import { focusOutcome, focusOutcomeLabel } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { SETUP_AGAIN_PATH } from '../../start/gettingStarted';
import { LanguageRow } from '../../ui/LanguageSelect';
import { ChoiceRow, SettingsGroup, SettingsRow } from '../../ui/SettingsKit';
import { useDesktop } from '../../ui/useDesktop';
import { CoachModeRow } from './CoachModeRow';
import { FocusDialog } from './FocusChanger';
import { t, tc } from '../../text/text';

/** Below `lg` the settings also lead to the pages the desktop's side panel holds. */
function PhoneLinks() {
  const navigate = useNavigate();
  return (
    <>
      <SettingsRow
        icon={UsersRound}
        tone="ac"
        title={t('Coaching')}
        subtitle={t('Your member ID, coach, clients and invite links')}
        onClick={() => navigate('/coaching')}
      />
      <SettingsRow
        icon={Cloud}
        tone="ac"
        title={t('Sync')}
        subtitle={t('What the server holds')}
        onClick={() => navigate('/profile/sync')}
      />
      <SettingsRow
        icon={Bot}
        tone="ac"
        title={t('Connect AI')}
        subtitle={t('Claude, ChatGPT and other assistants')}
        onClick={() => navigate('/connect')}
      />
      <SettingsRow
        icon={CodeXml}
        tone="ac"
        title={t('Developer')}
        subtitle={t('API keys and the API reference')}
        onClick={() => navigate('/developers')}
      />
      {hostedWeb.pages.map(
        ({ path, menu }) =>
          menu && (
            <SettingsRow
              key={path}
              icon={menu.icon}
              tone="ac"
              title={menu.label}
              subtitle={menu.hint}
              onClick={() => navigate(path)}
            />
          ),
      )}
      <SettingsRow
        icon={Database}
        tone="ac"
        title={t('Your data')}
        subtitle={t('Import, export, backup and delete')}
        onClick={() => navigate('/profile/data')}
      />
    </>
  );
}

/** To what the account has here, on a server that decides it account by account. */
function AccountPageRow() {
  const page = useAccountPage();
  const navigate = useNavigate();
  if (!page) return null;
  return (
    <SettingsRow
      icon={page.icon}
      tone="ac"
      title={page.title}
      subtitle={page.hint}
      onClick={() => navigate(page.to)}
    />
  );
}

/** How the portal looks. Kept by this browser, as the phone keeps its own. */
function BrowserSettings() {
  const { mode, setMode } = useTheme();
  return (
    <SettingsGroup label={t('Appearance')}>
      <LanguageRow />
      <ChoiceRow
        icon={Contrast}
        tone="bl"
        title={t('Theme')}
        hint={t('In this browser. System follows your computer or phone.')}
        options={[
          { value: 'system', label: tc('theme', 'System') },
          { value: 'light', label: tc('theme', 'Light') },
          { value: 'dark', label: tc('theme', 'Dark') },
        ]}
        value={mode}
        onChange={setMode}
      />
    </SettingsGroup>
  );
}

export function AccountSettings() {
  const { user } = useAuth();
  const { signOut, question } = useSignOut();
  const { prefs } = usePreferences();
  const desktop = useDesktop();
  const navigate = useNavigate();
  const [focusOpen, setFocusOpen] = useState(false);
  const focus = focusOutcomeLabel(focusOutcome(prefs));
  if (!user) return null;
  const provider = user.app_metadata?.provider ?? user.identities?.[0]?.provider ?? 'email';
  return (
    <>
      <SettingsGroup label={t('Account')}>
        <SettingsRow
          icon={Mail}
          tone="ac"
          title={user.email ?? t('Signed in')}
          subtitle={t('{provider} · member since {date}', {
            provider: provider === 'email' ? t('email') : provider,
            date: formatDateTime(user.created_at),
          })}
        />
        <AccountPageRow />
        {!desktop && <PhoneLinks />}
        <SettingsRow
          icon={ArrowLeftRight}
          tone="ac"
          title={t('App focus')}
          subtitle={desktop ? t('What the app and the web show; nothing is deleted') : focus}
          value={desktop ? focus : undefined}
          onClick={() => setFocusOpen(true)}
        />
        <CoachModeRow />
        <SettingsRow
          icon={Flag}
          tone="gr"
          title={t('Run the setup again')}
          subtitle={t('Goal, gym and history, as on the first start')}
          onClick={() => navigate(SETUP_AGAIN_PATH)}
        />
        <SettingsRow icon={LogOut} tone="rd" title={t('Sign out')} onClick={signOut} />
      </SettingsGroup>
      <BrowserSettings />
      {question}
      <FocusDialog open={focusOpen} onClose={() => setFocusOpen(false)} />
    </>
  );
}
