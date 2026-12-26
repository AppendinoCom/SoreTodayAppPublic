import { ArrowLeft, KeyRound } from 'lucide-react';
import { Link } from 'react-router-dom';
import { useCoachProfile } from '../../coaching/useCoaching';
import { config } from '../../config';
import { CapabilityNote } from '../../instance/CapabilityNote';
import { isWithheld, useCapabilities, useInstance } from '../../instance/useInstance';
import { CopyButton } from '../../ui/CopyKit';
import { NoticeLine } from '../../ui/NoticeLine';
import { PageColumns } from '../../ui/PageColumns';
import { PageHeader, SectionCard } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { chatInstruction } from './chatInstruction';
import { ClientSteps } from './ClientSteps';
import { ConnectedApps } from './ConnectedApps';
import { COACH_PROMPTS, OWN_PROMPTS } from './examplePrompts';
import { t } from '../../text/text';

function ChatSetup({ url }: { url: string }) {
  const text = chatInstruction(url);
  return (
    <SectionCard
      title={t('Let the assistant set it up')}
      actions={
        <CopyButton text={text} label={t('Copy instructions')} className="btn btn-primary btn-sm" />
      }
    >
      <p className="max-w-2xl text-sm">
        {t(
          'Paste the instructions into a chat with Claude, ChatGPT or any other assistant. It adds Sore Today, or tells you where to click. You only sign in, there is no key to copy.',
        )}
      </p>
      <pre
        tabIndex={0}
        aria-label={t('Instructions for the assistant')}
        className="scrollbar-thin mt-4 max-h-64 overflow-y-auto whitespace-pre-wrap rounded-2xl bg-seg p-4 font-mono text-xs leading-relaxed text-mu [overflow-wrap:anywhere] lg:rounded-control lg:border lg:border-line lg:bg-transparent"
      >
        {text}
      </pre>
    </SectionCard>
  );
}

function Prompts({ title, prompts }: { title: string; prompts: readonly string[] }) {
  return (
    <SectionCard title={title}>
      <ul className="divide-y divide-divider">
        {prompts.map((prompt) => (
          <li key={prompt} className="flex items-center gap-3 py-2">
            <span className="min-w-0 flex-1 text-sm">{prompt}</span>
            <CopyButton text={prompt} className="btn btn-ghost btn-sm shrink-0 text-mu" />
          </li>
        ))}
      </ul>
    </SectionCard>
  );
}

/** A server without the sign-in, or an account without the API, has nothing to set up here. */
function useSetUp(): 'offered' | 'no-sign-in' | 'withheld' {
  const instance = useInstance().data;
  const noApi = isWithheld(useCapabilities().data, 'api');
  if (noApi) return 'withheld';
  return instance?.mcp_sign_in === false ? 'no-sign-in' : 'offered';
}

function Main({ isCoach }: { isCoach: boolean }) {
  const setUp = useSetUp();
  const url = config.mcpUrl;
  return (
    <>
      <CapabilityNote name="api" />
      {setUp === 'no-sign-in' && (
        <NoticeLine icon={KeyRound}>
          {t(
            'This server does not let assistants connect by signing in yet. Programs can use it with an API key.',
          )}
        </NoticeLine>
      )}
      {setUp === 'offered' && (
        <>
          <ChatSetup url={url} />
          <ClientSteps url={url} />
          <Prompts title={t('Ask about your training')} prompts={OWN_PROMPTS} />
          {isCoach && <Prompts title={t('Ask about your clients')} prompts={COACH_PROMPTS} />}
        </>
      )}
    </>
  );
}

/** Connecting an assistant to the account: by a text for its chat, or step by step. */
export function ConnectPage() {
  const isCoach = useCoachProfile().data?.coach_mode ?? false;
  const desktop = useDesktop();
  return (
    <>
      <PageHeader
        title={t('Connect AI')}
        back={
          desktop ? undefined : (
            <Link to="/profile" className="link inline-flex items-center gap-1 text-sm">
              <ArrowLeft size={14} /> {t('Profile')}
            </Link>
          )
        }
        // Whoever came for a key, from the app's "MCP and API" too, finds it from here.
        actions={
          <Link to="/developers" className="btn btn-secondary btn-sm">
            <KeyRound size={14} /> {t('API keys')}
          </Link>
        }
      />
      <PageColumns
        main={<Main isCoach={isCoach} />}
        aside={
          <>
            <ConnectedApps />
            <SectionCard title={t('What an assistant can do')}>
              <ul className="space-y-2 text-[13px] text-mu">
                <li>{t('Read your workouts, records, plans, body and wellness data.')}</li>
                <li>
                  {t(
                    'With “Read and change”: log workouts, write routines and programs, plan the week.',
                  )}
                </li>
                <li>
                  {t(
                    'As a coach: read and plan your clients’ training, assign plans and write notes.',
                  )}
                </li>
                <li>{t('Never: delete your account, make API keys or connect other apps.')}</li>
              </ul>
            </SectionCard>
          </>
        }
      />
    </>
  );
}
