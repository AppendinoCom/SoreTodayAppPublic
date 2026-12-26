import { Client, StreamableHTTPClientTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { createMcpHttp, type McpHttp } from './http-handler.js';
import { TOOLS } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

let under: ApiUnderTest;
let mcp: McpHttp;
const clients: Client[] = [];

beforeAll(async () => {
  under = await startApiUnderTest();
  mcp = createMcpHttp({ apiUrl: 'http://api.test', fetch: under.fetch });
});
afterAll(async () => {
  await Promise.all(clients.map((c) => c.close()));
  await mcp.close();
  await under.api.close();
});

/** An MCP client of the hosted endpoint, signed in with `key`. */
async function connect(key: string | null): Promise<Client> {
  const client = new Client({ name: 'test-client', version: '1.0.0' });
  const transport = new StreamableHTTPClientTransport(new URL('http://mcp.test/mcp'), {
    fetch: (url, init) => mcp.fetch(new Request(url, init)),
    ...(key !== null && { requestInit: { headers: { authorization: `Bearer ${key}` } } }),
  });
  await client.connect(transport);
  clients.push(client);
  return client;
}

type Structured = Record<string, unknown>;
const data = (result: { structuredContent?: unknown }) => result.structuredContent as Structured;

describe('MCP over Streamable HTTP', () => {
  it('refuses a request without a token', async () => {
    const answer = await mcp.fetch(
      new Request('http://mcp.test/mcp', { method: 'POST', body: '{}' }),
    );
    expect(answer.status).toBe(401);
    expect(answer.headers.get('www-authenticate')).toContain('Bearer');
    await expect(connect(null)).rejects.toThrow();
  });

  it('lists every tool, each marked read-only or not', async () => {
    const { writeKey } = await under.lifter();
    const { tools } = await (await connect(writeKey)).listTools();
    expect(tools.map((t) => t.name).sort()).toEqual(TOOLS.map((t) => t.name).sort());
    const logSet = tools.find((t) => t.name === 'log_set');
    expect(logSet?.annotations?.readOnlyHint).toBe(false);
    expect(tools.find((t) => t.name === 'list_workouts')?.annotations?.readOnlyHint).toBe(true);
    const measurements = tools.find((t) => t.name === 'list_body_measurements');
    expect(measurements?.annotations?.readOnlyHint).toBe(true);
    const deleteFolder = tools.find((t) => t.name === 'delete_routine_folder');
    expect(deleteFolder?.annotations?.destructiveHint).toBe(true);
    const weekPlan = tools.find((t) => t.name === 'get_week_plan');
    expect(weekPlan?.annotations?.readOnlyHint).toBe(true);
    expect(tools.find((t) => t.name === 'get_wellness')?.annotations?.readOnlyHint).toBe(true);
    const remove = tools.find((t) => t.name === 'remove_planned_session');
    expect(remove?.annotations?.destructiveHint).toBe(true);
  });

  it('starts a workout, logs a set and lists it with a write key', async () => {
    const { writeKey } = await under.lifter();
    const client = await connect(writeKey);
    const started = await client.callTool({ name: 'start_workout', arguments: { name: 'Push' } });
    expect(started.isError).toBeFalsy();
    const workoutId = data(started)['id'] as string;

    const logged = await client.callTool({
      name: 'log_set',
      arguments: { workout_id: workoutId, exercise_id: 'lib.bench-press', weight: 80, reps: 8 },
    });
    expect(logged.isError).toBeFalsy();
    expect(data(logged)).toMatchObject({ type: 'working', index: 0, weight: 80, reps: 8 });
    expect(data(logged)).not.toHaveProperty('rir');

    const listed = await client.callTool({ name: 'list_workouts', arguments: {} });
    expect(data(listed)['workouts']).toEqual([
      expect.objectContaining({ id: workoutId, name: 'Push', exercises: 1, work_sets: 1 }),
    ]);
  });

  it('reads with a read key and refuses to write with it', async () => {
    const { readKey, writeKey } = await under.lifter();
    const writer = await connect(writeKey);
    const started = await writer.callTool({ name: 'start_workout', arguments: {} });
    const workoutId = data(started)['id'] as string;

    const reader = await connect(readKey);
    const listed = await reader.callTool({ name: 'list_workouts', arguments: {} });
    expect(listed.isError).toBeFalsy();
    expect(data(listed)['workouts']).toHaveLength(1);

    const refused = await reader.callTool({
      name: 'log_set',
      arguments: { workout_id: workoutId, exercise_id: 'lib.squat', weight: 100, reps: 5 },
    });
    expect(refused.isError).toBe(true);
    expect(JSON.stringify(refused.content)).toContain('write scope');
    const after = await reader.callTool({
      name: 'get_workout',
      arguments: { workout_id: workoutId },
    });
    expect(data(after)).not.toHaveProperty('exercises');
  });

  it('refuses a revoked key', async () => {
    const { userId, readKey } = await under.lifter();
    const keys = await under.api.call(userId, 'GET', '/v1/api-keys');
    const made = (keys.json() as { api_keys: { id: string; prefix: string }[] }).api_keys.find(
      (k) => readKey.startsWith(k.prefix),
    );
    await under.api.call(userId, 'DELETE', `/v1/api-keys/${made?.id ?? ''}`);
    await expect(connect(readKey)).rejects.toThrow();
  });
});
