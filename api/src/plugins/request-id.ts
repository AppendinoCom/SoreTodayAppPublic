import { randomUUID } from 'node:crypto';
import { LogController, type FastifyInstance, type FastifyServerOptions } from 'fastify';

/** Server options that give every request an id (client-supplied `x-request-id` or a fresh UUID). */
export const requestIdOptions: Pick<
  FastifyServerOptions,
  'requestIdHeader' | 'logController' | 'genReqId'
> = {
  requestIdHeader: 'x-request-id',
  logController: new LogController({ requestIdLogLabel: 'request_id' }),
  genReqId: () => randomUUID(),
};

/** Echoes the request id back to the client. */
export function registerRequestIdHeader(app: FastifyInstance): void {
  app.addHook('onSend', async (request, reply) => {
    void reply.header('x-request-id', request.id);
  });
}
