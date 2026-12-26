/**
 * The still of an exercise's video, as the app finds it (`app/lib/domain/media/youtube.dart`). The
 * server knows no pictures of its own; moving ones are a matter of the app and the web.
 */
const VIDEO_ID = /^[A-Za-z0-9_-]{11}$/;
const SCHEME = /^[A-Za-z][A-Za-z0-9+-]*:/;
const HOSTS = new Set([
  'youtube.com',
  'm.youtube.com',
  'music.youtube.com',
  'youtube-nocookie.com',
]);

/** The id of the video a YouTube link points to, with or without a scheme; null for other links. */
export function youtubeVideoId(link: string | null): string | null {
  const text = link?.trim() ?? '';
  if (text === '') return null;
  const url = URL.parse(SCHEME.test(text) ? text : `https://${text}`);
  if (url === null || (url.protocol !== 'https:' && url.protocol !== 'http:')) return null;
  const host = url.hostname.toLowerCase().replace(/^www\./, '');
  const path = url.pathname.split('/').filter((part) => part !== '');
  let id: string | null | undefined;
  if (host === 'youtu.be') id = path[0];
  else if (HOSTS.has(host))
    id =
      url.searchParams.get('v') ??
      (['embed', 'shorts', 'live', 'v'].includes(path[0] ?? '') ? path[1] : null);
  return id && VIDEO_ID.test(id) ? id : null;
}

/** The address of a small still of the video `link` points to; null for other links and none. */
export function videoStillOf(link: string | null): string | null {
  const id = youtubeVideoId(link);
  return id === null ? null : `https://img.youtube.com/vi/${id}/mqdefault.jpg`;
}
