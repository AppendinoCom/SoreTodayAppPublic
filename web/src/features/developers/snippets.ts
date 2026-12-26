import type { Endpoint, Schemas } from './reference/openapi';
import { exampleOf } from './reference/schemaView';

/** Where the examples read the key from, so that nobody writes it into a file. */
export const KEY_VARIABLE = 'SORETODAY_API_KEY';

const queryOf = (endpoint: Endpoint, schemas: Schemas): string => {
  const needed = endpoint.parameters.filter((p) => p.in === 'query' && p.required);
  const query = new URLSearchParams(
    needed.map((p) => [p.name, String(exampleOf(p.schema, schemas))]),
  ).toString();
  return query === '' ? '' : `?${query}`;
};

/** A single quote ends the quoted text of a shell; it is closed, escaped and opened again. */
const quoted = (text: string): string => `'${text.replaceAll("'", `'\\''`)}'`;

export function curlOf(endpoint: Endpoint, baseUrl: string, schemas: Schemas): string {
  const url = `${baseUrl}${endpoint.path}${queryOf(endpoint, schemas)}`;
  const parts = [
    `curl ${endpoint.method === 'GET' ? '' : `-X ${endpoint.method} `}"${url}"`,
    ...(endpoint.isPublic ? [] : [`  -H "Authorization: Bearer $${KEY_VARIABLE}"`]),
  ];
  if (endpoint.body !== null) {
    const body = JSON.stringify(exampleOf(endpoint.body, schemas, true), null, 2);
    parts.push('  -H "Content-Type: application/json"', `  -d ${quoted(body)}`);
  }
  return parts.join(' \\\n');
}

export type Language = 'curl' | 'python' | 'javascript';
export const LANGUAGES: { value: Language; label: string }[] = [
  { value: 'curl', label: 'curl' },
  { value: 'python', label: 'Python' },
  { value: 'javascript', label: 'JavaScript' },
];

/** Reading the latest workouts and logging a weigh-in: one call of each kind to begin with. */
export function startExample(language: Language, baseUrl: string): string {
  if (language === 'curl')
    return `export ${KEY_VARIABLE}="stk_…"

# Your last five workouts
curl "${baseUrl}/v1/workouts?limit=5" \\
  -H "Authorization: Bearer $${KEY_VARIABLE}"

# Log today's body weight (needs a key that may write)
curl -X POST "${baseUrl}/v1/body-weights" \\
  -H "Authorization: Bearer $${KEY_VARIABLE}" \\
  -H "Content-Type: application/json" \\
  -d "{\\"day\\": \\"$(date +%F)\\", \\"kilograms\\": 82.4}"`;
  if (language === 'python')
    return `import datetime, os
import requests  # pip install requests

api = requests.Session()
api.headers["Authorization"] = f"Bearer {os.environ['${KEY_VARIABLE}']}"
base = "${baseUrl}/v1"

# Your last five workouts
answer = api.get(f"{base}/workouts", params={"limit": 5})
answer.raise_for_status()
for workout in answer.json()["workouts"]:
    print(workout["started_at"], workout["name"])

# Log today's body weight (needs a key that may write)
today = datetime.date.today().isoformat()
api.post(f"{base}/body-weights", json={"day": today, "kilograms": 82.4}).raise_for_status()`;
  return `const base = "${baseUrl}/v1";
const headers = {
  Authorization: \`Bearer \${process.env.${KEY_VARIABLE}}\`,
  "Content-Type": "application/json",
};

// Your last five workouts
const answer = await fetch(\`\${base}/workouts?limit=5\`, { headers });
if (!answer.ok) throw new Error((await answer.json()).title);
const { workouts } = await answer.json();
for (const workout of workouts) console.log(workout.started_at, workout.name);

// Log today's body weight (needs a key that may write)
const day = new Date().toLocaleDateString("sv-SE");
await fetch(\`\${base}/body-weights\`, {
  method: "POST",
  headers,
  body: JSON.stringify({ day, kilograms: 82.4 }),
});`;
}
