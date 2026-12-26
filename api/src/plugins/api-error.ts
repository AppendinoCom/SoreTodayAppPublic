/** A client-facing failure: becomes an RFC 9457 problem with a machine-readable `code` (see problem-details.ts). */
export class ApiError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
    /** Extra members merged into the problem body (e.g. the devices of a `device_limit` error). */
    readonly extensions: Record<string, unknown> = {},
  ) {
    super(message);
    this.name = 'ApiError';
  }
}
