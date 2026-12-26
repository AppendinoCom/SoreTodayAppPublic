/** Settings from the environment; see mcp/.env.example. */
export function apiUrlFrom(env: NodeJS.ProcessEnv): string {
  const url = env['SORETODAY_API_URL'];
  if (url === undefined || url === '') throw new Error('Set SORETODAY_API_URL (the API base URL)');
  return new URL(url).toString();
}
