import { t } from '../../../text/text';

/**
 * The parts of an OpenAPI 3.1 document the API reference shows. The document is the one the API
 * generates from its code (`/openapi.json` of this site), so the reference never lags behind.
 */
export interface Schema {
  $ref?: string;
  type?: string | string[];
  format?: string;
  description?: string;
  enum?: unknown[];
  const?: unknown;
  default?: unknown;
  example?: unknown;
  examples?: unknown[];
  minimum?: number;
  exclusiveMinimum?: number;
  properties?: Record<string, Schema>;
  required?: string[];
  items?: Schema;
  anyOf?: Schema[];
  oneOf?: Schema[];
  allOf?: Schema[];
  additionalProperties?: boolean | Schema;
}

interface Parameter {
  name: string;
  in: string;
  required?: boolean;
  description?: string;
  schema: Schema;
}
interface Content {
  content?: Record<string, { schema?: Schema }>;
}
interface Operation {
  operationId?: string;
  summary?: string;
  description?: string;
  tags?: string[];
  security?: unknown[];
  parameters?: Parameter[];
  requestBody?: Content;
  responses: Record<string, Content>;
}
export interface OpenApiDocument {
  paths: Record<string, Record<string, Operation>>;
  components?: { schemas?: Record<string, Schema> };
}

export type Schemas = Record<string, Schema>;

export interface Endpoint {
  id: string;
  method: string;
  path: string;
  summary: string;
  description: string | null;
  isPublic: boolean;
  parameters: Parameter[];
  body: Schema | null;
  /** What a good answer holds; null when it is empty. */
  answer: { status: string; schema: Schema | null };
}
export interface EndpointGroup {
  id: string;
  label: string;
  endpoints: Endpoint[];
}

/** The groups in the order a newcomer needs them, with their names in the portal. */
const GROUPS: Record<string, string> = {
  workouts: t('Workouts and sets'),
  routines: t('Routines'),
  programs: t('Programs'),
  plan: t('Weekly plan'),
  catalog: t('Ready-made plans'),
  'smart workout': t('Smart workout'),
  exercises: t('Exercises'),
  stats: t('Statistics'),
  cardio: t('Cardio'),
  'body-weight': t('Body weight'),
  'body-measurements': t('Measurements'),
  wellness: t('Wellness'),
  gyms: t('Gyms'),
  coaching: t('Coaching'),
  sharing: t('Sharing'),
  profile: t('Training profile'),
  settings: t('Settings'),
  history: t('Import and export'),
  backup: t('Backup'),
  sync: t('Sync'),
  system: t('Server'),
};

/** Only a signed-in person may call these, no key does; they stay in the document. */
const SESSION_ONLY = new Set(['account', 'api-keys', 'connected-apps']);

const jsonOf = (part: Content | undefined): Schema | null =>
  part?.content?.['application/json']?.schema ?? null;

function answerOf(responses: Operation['responses']): Endpoint['answer'] {
  const status = Object.keys(responses).find((code) => code.startsWith('2')) ?? '200';
  const schema = jsonOf(responses[status]);
  return { status, schema: schema?.type === 'null' ? null : schema };
}

function endpointOf(method: string, path: string, operation: Operation): Endpoint {
  return {
    id: operation.operationId ?? `${method} ${path}`,
    method: method.toUpperCase(),
    path,
    summary: operation.summary ?? path,
    description: operation.description ?? null,
    isPublic: (operation.security ?? []).length === 0,
    parameters: (operation.parameters ?? []).filter((parameter) => parameter.in !== 'header'),
    body: jsonOf(operation.requestBody),
    answer: answerOf(operation.responses),
  };
}

/** Every endpoint a key may call, in the groups of the reference. */
export function endpointGroups(document: OpenApiDocument): EndpointGroup[] {
  const groups = new Map<string, Endpoint[]>(Object.keys(GROUPS).map((id) => [id, []]));
  for (const [path, operations] of Object.entries(document.paths))
    for (const [method, operation] of Object.entries(operations)) {
      const tag = operation.tags?.[0] ?? 'system';
      if (SESSION_ONLY.has(tag)) continue;
      groups.set(tag, [...(groups.get(tag) ?? []), endpointOf(method, path, operation)]);
    }
  return [...groups]
    .filter(([, endpoints]) => endpoints.length > 0)
    .map(([id, endpoints]) => ({ id, label: GROUPS[id] ?? id, endpoints }));
}

/** The endpoints whose method, path or summary has every word that was typed. */
export function searchEndpoints(groups: readonly EndpointGroup[], text: string): EndpointGroup[] {
  const words = text.toLowerCase().split(/\s+/).filter(Boolean);
  if (words.length === 0) return [...groups];
  return groups
    .map((group) => ({
      ...group,
      endpoints: group.endpoints.filter(({ method, path, summary }) => {
        const all = `${method} ${path} ${summary} ${group.label}`.toLowerCase();
        return words.every((word) => all.includes(word));
      }),
    }))
    .filter((group) => group.endpoints.length > 0);
}
