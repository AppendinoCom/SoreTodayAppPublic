const required = {
  supabaseUrl: (import.meta.env.VITE_SUPABASE_URL ?? '').trim().replace(/\/+$/, ''),
  supabaseKey: (import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY ?? '').trim(),
  apiBaseUrl: (import.meta.env.VITE_API_BASE_URL ?? '').trim().replace(/\/+$/, ''),
};

/** The MCP server; without an address of its own it answers next to the API. */
const mcpUrl =
  (import.meta.env.VITE_MCP_URL ?? '').trim().replace(/\/+$/, '') || `${required.apiBaseUrl}/mcp`;

export const config = {
  ...required,
  mcpUrl,
  configured: Boolean(required.supabaseUrl && required.supabaseKey && required.apiBaseUrl),
};

export const authCallbackUrl = (): string => `${window.location.origin}/auth/callback`;
