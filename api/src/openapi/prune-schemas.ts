interface Spec {
  paths?: Record<string, unknown>;
  components?: { schemas?: Record<string, unknown> };
}

const REF_PATTERN = /"#\/components\/schemas\/([^"]+)"/g;

function referencedBy(value: unknown): string[] {
  return [...JSON.stringify(value).matchAll(REF_PATTERN)].flatMap((match) => match[1] ?? []);
}

/**
 * Removes component schemas that no path reaches (directly or through other schemas).
 * The Zod transform also emits an `...Input` twin of every registered schema that is never used by a request.
 * Those kept are in the order of their names: the transform lists them as their modules were imported,
 * so moving an import would shuffle the whole document.
 */
export function pruneUnreferencedSchemas<T extends Spec>(spec: T): T {
  const schemas = spec.components?.schemas;
  if (schemas === undefined) return spec;
  const reachable = new Set<string>();
  const queue = referencedBy(spec.paths ?? {});
  for (const name of queue) {
    if (reachable.has(name)) continue;
    reachable.add(name);
    queue.push(...referencedBy(schemas[name] ?? {}));
  }
  const names = Object.keys(schemas).filter((name) => reachable.has(name));
  const kept = Object.fromEntries(names.sort().map((name) => [name, schemas[name]]));
  return { ...spec, components: { ...spec.components, schemas: kept } };
}
