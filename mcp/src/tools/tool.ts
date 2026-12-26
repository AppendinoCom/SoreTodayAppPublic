import type { McpServer } from '@modelcontextprotocol/server';
import { z } from 'zod';
import { ApiCallError, type ApiClient } from '../api-client.js';

/** What a tool needs besides its arguments. */
export interface ToolContext {
  api: ApiClient;
  /** Today's date, `YYYY-MM-DD`, for tools whose day is optional. */
  today(): string;
}

/** `read` tools work for every connected app; the others need the write scope. */
export type Access = 'read' | 'write' | 'delete';

export interface ToolSpec<S extends z.ZodObject> {
  name: string;
  title: string;
  description: string;
  access: Access;
  input: S;
  run(context: ToolContext, args: z.output<S>): Promise<Record<string, unknown>>;
}

/** A tool ready to be put on a server; the type of its arguments stays inside. */
export interface Tool {
  name: string;
  access: Access;
  register(server: McpServer, context: ToolContext): void;
}

const hints = {
  read: { readOnlyHint: true, openWorldHint: false },
  write: { readOnlyHint: false, destructiveHint: false, openWorldHint: false },
  delete: {
    readOnlyHint: false,
    destructiveHint: true,
    idempotentHint: true,
    openWorldHint: false,
  },
} as const;

/** Every tool takes `client_id`; a coach with an active link can act on that client's data. */
const clientId = z
  .uuid()
  .optional()
  .describe(
    'Coach only: act on this client’s data (their user_id from list_coach_relationships with an active link)',
  );

/**
 * What a capability the server withholds means to the lifter (ADR 0002). The server decides; the
 * text only says so, without guessing why or what it costs.
 */
const WITHHELD: Record<string, string> = {
  api: 'This account may not use the API on this server, so MCP tools do not work for it. The data stays in the app.',
  sync: 'This account does not sync to this server, so its data is not here.',
  coach: 'This account may not manage clients on this server.',
  publish: 'This account may not publish on this server.',
};

function apiErrorText(error: ApiCallError): string {
  if (error.status === 403 && error.code === 'insufficient_scope') {
    return 'This connection may only read. To change data, disconnect Sore Today in this app and connect it again, and allow changes when signing in. (An API key needs the write scope.)';
  }
  if (error.code === 'capability_required') {
    // A server that names a page has its own sentence for it.
    if (error.helpUrl !== null) return `${error.message} ${error.helpUrl}`;
    const plain = error.capability === null ? undefined : WITHHELD[error.capability];
    return plain ?? `This account may not use ${error.capability ?? 'this'} on this server.`;
  }
  return `${error.code} (${error.status}): ${error.message}`;
}

/** The answer of a tool that did not work: the reason in words, for the assistant to pass on. */
function failure(error: unknown) {
  const text =
    error instanceof ApiCallError
      ? apiErrorText(error)
      : `Unexpected error: ${error instanceof Error ? error.message : String(error)}`;
  return { isError: true, content: [{ type: 'text' as const, text }] };
}

export function tool<S extends z.ZodObject>(spec: ToolSpec<S>): Tool {
  return {
    name: spec.name,
    access: spec.access,
    register(server, context) {
      // The SDK sees the plain object schema; the arguments it validated are parsed once more
      // here, which gives them their type back. `client_id` is added to every tool in one place.
      const inputSchema = spec.input.extend({ client_id: clientId });
      server.registerTool(
        spec.name,
        {
          title: spec.title,
          description: spec.description,
          inputSchema,
          annotations: { title: spec.title, ...hints[spec.access] },
        },
        async (args) => {
          try {
            const { client_id, ...own } = inputSchema.parse(args);
            const scoped: ToolContext =
              typeof client_id !== 'string'
                ? context
                : { ...context, api: context.api.withClient(client_id) };
            const result = await spec.run(scoped, spec.input.parse(own));
            return {
              content: [{ type: 'text' as const, text: JSON.stringify(result) }],
              structuredContent: result,
            };
          } catch (error) {
            return failure(error);
          }
        },
      );
    },
  };
}
