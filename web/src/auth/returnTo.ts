const RETURN_KEY = 'soretoday.returnTo';

/** The page the lifter signed out from on purpose; the next sign-in, maybe someone else's, skips it. */
let signedOutFrom: string | null = null;

/** Signing out on purpose: the page left behind is not one to come back to. */
export function forgetReturnTo(path: string): void {
  signedOutFrom = path;
  try {
    window.sessionStorage.removeItem(RETURN_KEY);
  } catch {
    // Nothing was kept.
  }
}

/** Remembers a protected page (an invite link, for instance) across the sign-in flow. */
export function rememberReturnTo(path: string): void {
  try {
    if (path === '/' || path.startsWith('/login') || path.startsWith('/auth/')) return;
    if (path === signedOutFrom) return;
    window.sessionStorage.setItem(RETURN_KEY, path);
  } catch {
    // Storage can be unavailable; signing in still lands on Today.
  }
}

/** Signing in as someone else on purpose: the next account comes back to the same page. */
export function returnAsSomeoneElse(path: string): void {
  signedOutFrom = null;
  rememberReturnTo(path);
}

/** The remembered page, used once; `/` when there is none. */
export function takeReturnTo(): string {
  signedOutFrom = null;
  try {
    const path = window.sessionStorage.getItem(RETURN_KEY);
    window.sessionStorage.removeItem(RETURN_KEY);
    return path && path.startsWith('/') && !path.startsWith('//') ? path : '/';
  } catch {
    return '/';
  }
}
