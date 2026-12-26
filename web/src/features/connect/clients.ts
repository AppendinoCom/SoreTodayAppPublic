import { t } from '../../text/text';

/**
 * How to add the MCP server to each assistant, by their own guides (read 2026-12-24). The steps
 * are also part of the text a person pastes into a chat (`chatInstruction.ts`), so they are plain
 * sentences here and not components.
 */
export type ClientId =
  'claude' | 'chatgpt' | 'claudeCode' | 'codex' | 'cursor' | 'gemini' | 'grok' | 'other';

export interface ClientGuide {
  id: ClientId;
  label: string;
  /** The page of the assistant the steps start on. */
  opens?: { label: string; url: string };
  steps: string[];
  /** A command or a file to copy, for assistants set up by text. */
  code?: { label: string; text: string };
  note?: string;
}

export const SERVER_NAME = 'Sore Today';
/** The name in files and commands, where a space is in the way. */
export const SERVER_ID = 'soretoday';

const SIGN_IN = t('Sign in to Sore Today on the page that opens and press Allow.');

export const jsonConfig = (url: string): string =>
  JSON.stringify({ mcpServers: { [SERVER_ID]: { url } } }, null, 2);

/** Opens the editor with the server filled in; the format is that of its install links. */
export const cursorLink = (url: string): string => {
  const query = new URLSearchParams({ name: SERVER_ID, config: btoa(JSON.stringify({ url })) });
  return `cursor://anysphere.cursor-deeplink/mcp/install?${query.toString()}`;
};

const chatApps = (): ClientGuide[] => [
  {
    id: 'claude',
    label: 'Claude',
    opens: { label: t('Open Connectors in Claude'), url: 'https://claude.ai/customize/connectors' },
    steps: [
      t('Open Connectors in Claude, on the web or in the desktop app.'),
      t('Choose Add, then Add custom connector.'),
      t('Paste the server address, name it {serverName}, and choose Add.', {
        serverName: SERVER_NAME,
      }),
      t('Choose Connect. {signIn}', { signIn: SIGN_IN }),
    ],
    note: t(
      'It then works in the phone app too. The free plan allows one custom connector; in Team and Enterprise an owner adds it for everyone.',
    ),
  },
  {
    id: 'chatgpt',
    label: 'ChatGPT',
    opens: { label: t('Open ChatGPT'), url: 'https://chatgpt.com' },
    steps: [
      t('Open ChatGPT in a browser on a computer and go to Plugins.'),
      t('Choose the plus button, then Add custom MCP server.'),
      t('Name it {serverName} and paste the server address under Connection.', {
        serverName: SERVER_NAME,
      }),
      t(
        'Set Authentication to OAuth, tick “I understand and want to continue” and choose Create as a plugin.',
      ),
      SIGN_IN,
      t('In a new chat, turn {serverName} on in the plus menu next to the message box.', {
        serverName: SERVER_NAME,
      }),
    ],
    note: t('Which plans may add a server, and whether it may change data, is up to ChatGPT.'),
  },
];

const terminals = (url: string): ClientGuide[] => [
  {
    id: 'claudeCode',
    label: 'Claude Code',
    steps: [
      t('Run the command in a terminal.'),
      t('Start Claude Code, type /mcp, pick {serverId} and choose Authenticate.', {
        serverId: SERVER_ID,
      }),
      SIGN_IN,
    ],
    code: {
      label: t('Terminal'),
      text: `claude mcp add --transport http --scope user ${SERVER_ID} ${url}`,
    },
  },
  {
    id: 'codex',
    label: 'Codex',
    steps: [t('Run both commands in a terminal.'), SIGN_IN],
    code: {
      label: t('Terminal'),
      text: `codex mcp add ${SERVER_ID} --url ${url}\ncodex mcp login ${SERVER_ID}`,
    },
  },
  {
    id: 'gemini',
    label: 'Gemini CLI',
    steps: [
      t('Run the command in a terminal.'),
      t('Start Gemini CLI and type /mcp auth {serverId}.', { serverId: SERVER_ID }),
      SIGN_IN,
    ],
    code: {
      label: t('Terminal'),
      text: `gemini mcp add --scope user --transport http ${SERVER_ID} ${url}`,
    },
    note: t('The Gemini app itself does not take servers of your own.'),
  },
];

const others = (url: string): ClientGuide[] => [
  {
    id: 'cursor',
    label: 'Cursor',
    opens: { label: t('Add to Cursor'), url: cursorLink(url) },
    steps: [
      t('Choose Add to Cursor and confirm, or put the text below into ~/.cursor/mcp.json.'),
      t('In the MCP settings choose Connect next to {serverId}.', { serverId: SERVER_ID }),
      SIGN_IN,
    ],
    code: { label: '~/.cursor/mcp.json', text: jsonConfig(url) },
  },
  {
    id: 'grok',
    label: 'Grok',
    opens: { label: t('Open Connectors in Grok'), url: 'https://grok.com/connectors' },
    steps: [
      t('Open Connectors in Grok.'),
      t('Choose New Connector, then Custom.'),
      t('Name it {serverName} and paste the server address.', { serverName: SERVER_NAME }),
      SIGN_IN,
    ],
  },
  {
    id: 'other',
    label: t('Another app'),
    steps: [
      t('Look for MCP servers or custom connectors in the settings of the app.'),
      t(
        'Add a remote server (Streamable HTTP) with the server address. Leave the client ID, the secret and any key empty.',
      ),
      SIGN_IN,
    ],
    code: { label: t('For apps set up by a file'), text: jsonConfig(url) },
    note: t('The app has to support remote MCP servers with OAuth sign-in.'),
  },
];

/** The order of the switch: what most people use first. */
export function clientGuides(url: string): ClientGuide[] {
  return [...chatApps(), ...terminals(url), ...others(url)];
}
