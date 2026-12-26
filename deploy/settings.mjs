/* global URL */
const ON_THIS_DEVICE = new Set(['localhost', '127.0.0.1', '[::1]']);

function addressErrors(address) {
  let url;
  try {
    url = new URL(address);
  } catch {
    return [`PUBLIC_URL is not an address: ${address}`];
  }
  const errors = [];
  if (address !== url.origin) {
    errors.push(
      `PUBLIC_URL is only the address, without a path or a slash at the end: ${url.origin}`,
    );
  }
  if (url.protocol !== 'https:' && !ON_THIS_DEVICE.has(url.hostname)) {
    errors.push('PUBLIC_URL has to be https; the phone app takes http only for localhost');
  }
  return errors;
}

/** What keeps the server from working (`errors`) and what its operator should know (`notes`). */
export function checkSettings(env) {
  const errors = addressErrors(env.PUBLIC_URL ?? '');
  const notes = [];
  if (env.SMTP_HOST && !env.SMTP_FROM) {
    errors.push('SMTP_FROM is missing: the address the sign-in codes are mailed from');
  }
  if (!env.SMTP_HOST) {
    notes.push(
      'no mail: a sign-in code comes from `docker compose exec api sign-in-code <address>`',
    );
  }
  if (!env.SOURCE_URL) {
    notes.push(
      'SOURCE_URL is empty: the licence asks you to offer the source to people who use this server',
    );
  }
  return { errors, notes };
}
