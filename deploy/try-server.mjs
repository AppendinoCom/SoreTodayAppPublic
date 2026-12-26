/* global console, fetch, process, setTimeout */
// Tries a running server the way people use it: signs in with a code, logs a workout, reads it through
// MCP, stops and starts the server and reads the workout again. The account it makes is deleted in the
// end. Run it in the folder of compose.yaml:
//
//   node deploy/try-server.mjs [address] [--no-restart]
import { execFileSync } from 'node:child_process';
import { randomUUID } from 'node:crypto';

const args = process.argv.slice(2);
const address = (args.find((each) => !each.startsWith('-')) ?? 'http://localhost:8080').replace(
  /\/+$/,
  '',
);
const email = `try-${randomUUID()}@example.com`;
const workout = { id: randomUUID(), name: 'Trying the server' };

const compose = (...command) =>
  execFileSync('docker', ['compose', ...command], {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 2],
  });

async function call(method, path, { token, body, headers = {} } = {}) {
  const answer = await fetch(address + path, {
    method,
    headers: {
      ...(token && { authorization: `Bearer ${token}` }),
      ...(body && { 'content-type': 'application/json' }),
      ...headers,
    },
    ...(body && { body: JSON.stringify(body) }),
  });
  const text = await answer.text();
  if (!answer.ok) throw new Error(`${method} ${path} answered ${answer.status}: ${text}`);
  return text;
}
const json = async (...request) => JSON.parse(await call(...request));

/** The server's own description, once it answers; two minutes at most. */
async function instance() {
  for (let tries = 0; ; tries += 1) {
    try {
      return await json('GET', '/v1/instance');
    } catch (error) {
      if (tries === 60) throw error;
      await new Promise((resolve) => setTimeout(resolve, 2000));
    }
  }
}

async function signIn(publishableKey) {
  const headers = { apikey: publishableKey };
  await call('POST', '/auth/v1/otp', { headers, body: { email, create_user: true } });
  const token = compose('exec', '-T', 'api', 'sign-in-code', email).trim();
  const session = await json('POST', '/auth/v1/verify', {
    headers,
    body: { type: 'email', email, token },
  });
  return session.access_token;
}

/** One request to the MCP server; it answers with JSON or with a single event. */
async function mcp(token, method, params) {
  const text = await call('POST', '/mcp', {
    token,
    headers: { accept: 'application/json, text/event-stream' },
    body: { jsonrpc: '2.0', id: 1, method, params },
  });
  const data = text.startsWith('{') ? text : /^data: (.*)$/m.exec(text)?.[1];
  const { result, error } = JSON.parse(data ?? '{}');
  if (error || !result || result.isError) throw new Error(`MCP ${method} answered ${text}`);
  return result;
}

const said = (what) => console.log(`ok  ${what}`);

let session;
try {
  const { name, auth } = await instance();
  said(`${name} answers at ${address}`);
  session = await signIn(auth.publishable_key);
  said('signed in with a code');

  await call('POST', '/v1/workouts', { token: session, body: workout });
  const set = { exercise_id: 'lib.0025', weight: 60, reps: 8 };
  await call('POST', `/v1/workouts/${workout.id}/sets`, { token: session, body: set });
  await call('POST', `/v1/workouts/${workout.id}/finish`, { token: session, body: {} });
  said('logged a workout through the API');

  const { key } = await json('POST', '/v1/api-keys', { token: session, body: { name: 'try' } });
  await mcp(key, 'initialize', {
    protocolVersion: '2025-06-18',
    capabilities: {},
    clientInfo: { name: 'try-server', version: '1' },
  });
  const { tools } = await mcp(key, 'tools/list', {});
  const listed = await mcp(key, 'tools/call', { name: 'list_workouts', arguments: {} });
  if (!JSON.stringify(listed).includes(workout.name))
    throw new Error('MCP does not see the workout');
  said(`read it through MCP, which has ${tools.length} tools`);

  if (!args.includes('--no-restart')) {
    compose('down');
    compose('up', '--detach');
    await instance();
    const kept = await json('GET', `/v1/workouts/${workout.id}`, { token: key });
    if (kept.exercises.length !== 1) throw new Error('The workout is not whole after a restart');
    said('the workout is there after the server was taken down and started');
  }
} catch (error) {
  console.error(`failed: ${error.message}`);
  process.exitCode = 1;
} finally {
  if (session) {
    const { auth_user: login } = await json('DELETE', '/v1/account', { token: session });
    said(`deleted the account (sign-in: ${login})`);
  }
}
