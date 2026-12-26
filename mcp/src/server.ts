import { McpServer } from '@modelcontextprotocol/server';
import { createApiClient, type FetchLike } from './api-client.js';
import { bodyTools } from './tools/body.tools.js';
import { catalogTools } from './tools/catalog.tools.js';
import { coachClientTools } from './tools/coach-clients.tools.js';
import { coachingTools } from './tools/coaching.tools.js';
import { folderTools } from './tools/folders.tools.js';
import { gymTools } from './tools/gyms.tools.js';
import { sharingTools } from './tools/sharing.tools.js';
import { insightTools } from './tools/insights.tools.js';
import { planCheckTools } from './tools/plan-check.tools.js';
import { planTools } from './tools/plans.tools.js';
import { profileTools } from './tools/profile.tools.js';
import { programEditTools } from './tools/program-edit.tools.js';
import { programRunTools } from './tools/program-run.tools.js';
import { readinessTools } from './tools/readiness.tools.js';
import { routineWeekTools } from './tools/routine-week.tools.js';
import { statsTools } from './tools/stats.tools.js';
import { suggestTools } from './tools/suggest.tools.js';
import type { Tool, ToolContext } from './tools/tool.js';
import { weekPlanTools } from './tools/week-plan.tools.js';
import { wellnessTools } from './tools/wellness.tools.js';
import { workoutEditTools } from './tools/workout-edit.tools.js';
import { workoutTools } from './tools/workouts.tools.js';

export const TOOLS: readonly Tool[] = [
  ...workoutTools,
  ...workoutEditTools,
  ...insightTools,
  ...statsTools,
  ...planTools,
  ...planCheckTools,
  ...catalogTools,
  ...programEditTools,
  ...programRunTools,
  ...folderTools,
  ...sharingTools,
  ...weekPlanTools,
  ...routineWeekTools,
  ...suggestTools,
  ...gymTools,
  ...bodyTools,
  ...profileTools,
  ...wellnessTools,
  ...readinessTools,
  ...coachingTools,
  ...coachClientTools,
];

export const SERVER_INFO = { name: 'soretoday', version: '0.1.0' };

const INSTRUCTIONS = [
  'Sore Today is a strength-training log. Weights are in kilograms, given and read; talk to the lifter in their unit (weight_unit of get_training_profile).',
  'Exercise ids come from search_exercises; library exercises start with `lib.`.',
  'From a photo of a machine: say what you take it for, look it up with search_exercises (by name, then by equipment and muscle), offer the closest few and let the lifter pick. Only when none is right create_exercise, once they agree to its name and muscles. A machine in a photo tells no weight, reps or calories: ask.',
  'From photos of a gym: match what you see to list_gym_equipment, show the list with what you are unsure of, ask what the photos miss, and save_gym once they agree.',
  'RIR is optional: log one only when the lifter gives it, never on a warm-up.',
  'The lifter connects by signing in on the Sore Today website; never ask them for a password, a code or a key.',
  'A coach links to a client by member id (request_coaching) or an invite link; once list_coach_relationships shows an active link, pass that client’s user_id as client_id to other tools to read or manage their training.',
  'Wellness numbers come from the lifter’s phone: estimates against their own normal, not medical advice.',
].join(' ');

/** One MCP server for one sign-in: every tool calls the API with the token of the request. */
export function createSoreTodayServer(context: ToolContext): McpServer {
  const server = new McpServer(SERVER_INFO, {
    capabilities: { tools: {} },
    instructions: INSTRUCTIONS,
  });
  for (const tool of TOOLS) tool.register(server, context);
  return server;
}

export interface ServerSettings {
  apiUrl: string;
  fetch?: FetchLike;
  now?: () => Date;
}

export function contextFor(settings: ServerSettings, apiKey: string): ToolContext {
  const now = settings.now ?? (() => new Date());
  return {
    api: createApiClient({
      baseUrl: settings.apiUrl,
      apiKey,
      ...(settings.fetch && { fetch: settings.fetch }),
    }),
    today: () => now().toISOString().slice(0, 10),
  };
}
