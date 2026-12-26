const SCHEME = /^[a-z][a-z0-9+-]*:/i;
const VIDEO_ID = /^[\w-]{11}$/;
const YOUTUBE = new Set([
  'youtube.com',
  'm.youtube.com',
  'music.youtube.com',
  'youtube-nocookie.com',
]);

/**
 * What was typed as a link with a scheme, or null when it is not one of the web: `youtu.be/x`
 * gets https, `mailto:x` and a host without a dot (`hello`) are no links (the app's `webUri`).
 */
export function webLink(text: string): string | null {
  const typed = text.trim();
  if (typed === '') return null;
  const link = SCHEME.test(typed) ? typed : `https://${typed}`;
  if (!URL.canParse(link)) return null;
  const { protocol, hostname, href } = new URL(link);
  return hostname.includes('.') && /^https?:$/.test(protocol) ? href : null;
}

/** Whether a link leads to a YouTube video, whose still can be shown (the app's `youtubeVideoId`). */
export function isYoutubeVideo(link: string): boolean {
  const href = webLink(link);
  if (href === null) return false;
  const { hostname, pathname, searchParams } = new URL(href);
  const host = hostname.toLowerCase().replace(/^www\./, '');
  const [first = '', second = ''] = pathname.split('/').filter(Boolean);
  if (host === 'youtu.be') return VIDEO_ID.test(first);
  if (!YOUTUBE.has(host)) return false;
  const embedded = ['embed', 'shorts', 'live', 'v'].includes(first) ? second : '';
  return VIDEO_ID.test(searchParams.get('v') ?? embedded);
}
