import { clientGuides, SERVER_NAME, type ClientGuide } from './clients';
import { t } from '../../text/text';

function guideText({ label, opens, steps, code }: ClientGuide): string {
  // A link only a browser follows is no use to an assistant that runs commands.
  const page = opens?.url.startsWith('https:') ? ` (${opens.url})` : '';
  const numbered = steps.map((step, index) => `  ${index + 1}. ${step}`);
  const lines = code?.text.split('\n').map((line) => `     ${line}`) ?? [];
  return [`${label}${page}:`, ...numbered, ...(code ? [`  ${code.label}:`, ...lines] : [])].join(
    '\n',
  );
}

/**
 * What a person pastes into a chat so that the assistant sets the connection up, or walks them
 * through it. Complete in itself: many assistants cannot open a page.
 */
export function chatInstruction(url: string): string {
  return t(
    "Connect {serverName}, my training log, to this app as an MCP server and take me through it.\n\nServer name: {serverName}\nServer address: {url}\nType: remote, Streamable HTTP\nSign-in: OAuth. A {serverName} page opens in my browser, I sign in there and press Allow. There is no API key, token, client ID or secret, so never ask me for one, nor for my password or e-mail code.\n\nIf you can run commands or edit files on my computer, set it up yourself and tell me when to sign in. If you cannot, find the app we are in below and give me its steps one at a time, waiting for me after each. If a name in the menu differs from what I see, help me find it. If this app cannot add such a server, say so and name one that can.\n\n{clientGuides}\n\nOnce it is connected:\n- Check it: read my training profile and my last workouts and tell me in two or three sentences what you see.\n- Ask me before you delete anything or change a plan I follow.\n- If I coach other people, list my clients and ask whose training to look at. To work on a client's training pass their user id as client_id.\n- Answer in the language I write in.",
    { serverName: SERVER_NAME, url, clientGuides: clientGuides(url).map(guideText).join('\n\n') },
  );
}
