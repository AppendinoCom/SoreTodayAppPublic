import Fastify, { type FastifyInstance } from 'fastify';
import { serializerCompiler, validatorCompiler } from 'fastify-type-provider-zod';
import { afterEach, describe, expect, it } from 'vitest';
import { type DatabaseProbe, probeWithin, registerHealthRoutes } from './health.routes.js';

interface Harness {
  app: FastifyInstance;
  logs: { level: number; msg: string }[];
}

function healthApp(probe: DatabaseProbe, timeoutMs = 50, commit?: string | null): Harness {
  const logs: Harness['logs'] = [];
  const stream = {
    write: (line: string) => logs.push(JSON.parse(line) as Harness['logs'][number]),
  };
  const app = Fastify({ logger: { level: 'info', stream } });
  app.setValidatorCompiler(validatorCompiler);
  app.setSerializerCompiler(serializerCompiler);
  registerHealthRoutes(app, probe, { timeoutMs, commit });
  return { app, logs };
}

const never: DatabaseProbe = () => new Promise<boolean>(() => undefined);

describe('health route', () => {
  let current: FastifyInstance | undefined;
  afterEach(async () => {
    await current?.close();
    current = undefined;
  });

  it('answers GET and HEAD with 200 without credentials while the database answers', async () => {
    const { app } = healthApp(async () => true);
    current = app;
    const get = await app.inject({ method: 'GET', url: '/health' });
    expect(get.statusCode).toBe(200);
    expect(get.json()).toEqual({ status: 'ok', database: 'ok', commit: null });
    expect(get.headers['cache-control']).toBe('no-store');
    const head = await app.inject({ method: 'HEAD', url: '/health' });
    expect(head.statusCode).toBe(200);
    expect(head.body).toBe('');
  });

  it('answers 503 to GET and HEAD when the database does not answer', async () => {
    const { app } = healthApp(async () => false);
    current = app;
    const get = await app.inject({ method: 'GET', url: '/health' });
    expect(get.statusCode).toBe(503);
    expect(get.json()).toEqual({ status: 'degraded', database: 'unreachable', commit: null });
    expect((await app.inject({ method: 'HEAD', url: '/health' })).statusCode).toBe(503);
  });

  it('names the commit of the running build, healthy or not', async () => {
    const healthy = healthApp(async () => true, 50, 'abc1234');
    current = healthy.app;
    const ok = await healthy.app.inject({ method: 'GET', url: '/health' });
    expect(ok.json()).toEqual({ status: 'ok', database: 'ok', commit: 'abc1234' });
    await healthy.app.close();

    const failing = healthApp(async () => false, 50, 'abc1234');
    current = failing.app;
    const degraded = await failing.app.inject({ method: 'GET', url: '/health' });
    expect(degraded.json()).toMatchObject({ commit: 'abc1234' });
  });

  it('answers 503 when the database is too slow instead of hanging the monitor', async () => {
    const { app } = healthApp(never, 20);
    current = app;
    const response = await app.inject({ method: 'GET', url: '/health' });
    expect(response.statusCode).toBe(503);
  });

  it('logs nothing for a healthy ping and a warning for a failed one', async () => {
    const healthy = healthApp(async () => true);
    current = healthy.app;
    await healthy.app.inject({ method: 'GET', url: '/health' });
    expect(healthy.logs.filter((log) => log.msg !== 'Server listening')).toEqual([]);
    await healthy.app.close();

    const failing = healthApp(async () => false);
    current = failing.app;
    await failing.app.inject({ method: 'GET', url: '/health' });
    expect(failing.logs.map((log) => log.msg)).toContain('health check: database unreachable');
  });
});

describe('probeWithin', () => {
  it('passes the answer through', async () => {
    expect(await probeWithin(async () => true, 50)).toBe(true);
    expect(await probeWithin(async () => false, 50)).toBe(false);
  });

  it('treats a throwing or late probe as unreachable', async () => {
    expect(await probeWithin(() => Promise.reject(new Error('down')), 50)).toBe(false);
    expect(await probeWithin(never, 10)).toBe(false);
  });
});
