import { APP_SCHEME } from './appLink';

/** A public link to a shared plan: the page `…/p/<slug>` of any Sore Today server. */
export interface ShareLink {
  /** The page, without query or fragment. */
  page: string;
  slug: string;
}

const SLUG = /^[a-z2-9]{10}$/;
const LOOPBACK = new Set(['localhost', '127.0.0.1', '[::1]']);

function urlOf(text: string): URL | null {
  try {
    return new URL(text);
  } catch {
    return null;
  }
}

/** With `https://` where the link came without a scheme, `http://` for this device. */
function withScheme(text: string): URL | null {
  const url = urlOf(text.includes('://') ? text : `https://${text}`);
  if (url && !text.includes('://') && LOOPBACK.has(url.hostname)) url.protocol = 'http:';
  return url;
}

/** The page a link of the app itself opens; the link as it is when it is any other. */
function pageOf(url: URL | null): URL | null {
  if (url?.protocol !== `${APP_SCHEME}:`) return url;
  return url.host === 'plan' ? urlOf(url.searchParams.get('link') ?? '') : null;
}

/**
 * Reads a link someone sent, as the app does (`app/lib/domain/export/share_link.dart`): the page
 * with or without `https://`, or the app's own link to it. Null for anything else; plain `http` is
 * taken only for this device.
 */
export function parseShareLink(text: string): ShareLink | null {
  const trimmed = text.trim();
  if (trimmed === '' || /\s/.test(trimmed)) return null;
  const url = pageOf(withScheme(trimmed));
  if (!url) return null;
  const isAllowed =
    url.protocol === 'https:' || (url.protocol === 'http:' && LOOPBACK.has(url.hostname));
  const segments = url.pathname.split('/').filter(Boolean);
  const slug = segments.at(-1) ?? '';
  if (!isAllowed || segments.at(-2) !== 'p' || !SLUG.test(slug)) return null;
  return { page: `${url.origin}/${segments.join('/')}`, slug };
}
