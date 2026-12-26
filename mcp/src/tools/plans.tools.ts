import { z } from 'zod';
import {
  plannedSession,
  routineDetail,
  routineSummary,
  withoutEmpty,
  type ApiPlannedSession,
  type ApiRoutine,
} from '../compact.js';
import { documentOfWeek } from '../compact-plan.js';
import { percentWeights, type ApiPercentLoads } from '../percent-weights.js';
import { slotInput } from './slot-input.js';
import { tool } from './tool.js';
import { programWeeks } from './week-kind.js';

const weekKindNote =
  'Each week has a kind: normal, intro or deload. An explicit `kind` on the week wins; without it the label decides ("deload" anywhere → deload, the word "intro" → intro, else normal). In intro and deload weeks the lifter does not chase the RIR/RPE target, and their sets are neither progress nor a regression.';

const id = z.string().min(1).max(200);

interface ApiRun {
  cycle: number;
  is_active: boolean;
  paused_at: string | null;
}

interface ApiProgram {
  id: string;
  name: string;
  run: ApiRun | null;
  document?: Record<string, unknown>;
  changes?: unknown[];
  percent_loads?: ApiPercentLoads[];
}

const percentNote =
  '`percent_weights` tells what planned percentages of the one-rep max come to in kilograms, rounded down to what can be loaded; `one_rep_max_kg` null means the log has no recent heavy set to count from yet.';

interface ApiPlanToday extends Record<string, unknown> {
  program: ({ percent_loads?: ApiPercentLoads[] } & Record<string, unknown>) | null;
  planned_sessions?: ApiPlannedSession[];
}

const runOf = (run: ApiRun | null) =>
  run === null ? null : { cycle: run.cycle, active: run.is_active, paused: run.paused_at !== null };

const progression = z.string().max(40).nullable().optional().describe('linear, double, … or null');
const routineNote = z
  .string()
  .max(2000)
  .nullable()
  .optional()
  .describe("The lifter's note, shown at the top of each workout of the routine; null for none");

const folderId = id
  .nullable()
  .optional()
  .describe('Folder id from list_routine_folders; null for no folder');

export const listRoutines = tool({
  name: 'list_routines',
  title: 'List routines',
  description: "The lifter's routines, in their order.",
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const { routines } = await api.get<{ routines: ApiRoutine[] }>('v1/routines');
    return { routines: routines.map(routineSummary) };
  },
});

export const getRoutine = tool({
  name: 'get_routine',
  title: 'Get a routine',
  description: `A routine with its slots and planned sets. ${percentNote}`,
  access: 'read',
  input: z.object({ routine_id: id }),
  async run({ api }, { routine_id }) {
    return routineDetail(
      await api.get<ApiRoutine>(`v1/routines/${encodeURIComponent(routine_id)}`),
    );
  },
});

export const createRoutine = tool({
  name: 'create_routine',
  title: 'Create a routine',
  description: 'Creates a routine at the end of the list, optionally in a folder.',
  access: 'write',
  input: z.object({
    name: z.string().trim().min(1).max(500),
    slots: z.array(slotInput).max(100).optional(),
    progression,
    note: routineNote,
    folder_id: folderId,
  }),
  async run({ api }, input) {
    return routineDetail(await api.send<ApiRoutine>('POST', 'v1/routines', input));
  },
});

export const updateRoutine = tool({
  name: 'update_routine',
  title: 'Update a routine',
  description:
    'Renames a routine, replaces its slots (the whole list), its progression or its note, or moves it to another folder.',
  access: 'write',
  input: z.object({
    routine_id: id,
    name: z.string().trim().min(1).max(500).optional(),
    slots: z.array(slotInput).max(100).optional(),
    progression,
    note: routineNote,
    folder_id: folderId,
  }),
  async run({ api }, { routine_id, ...change }) {
    return routineDetail(
      await api.send<ApiRoutine>('PATCH', `v1/routines/${encodeURIComponent(routine_id)}`, change),
    );
  },
});

export const deleteRoutine = tool({
  name: 'delete_routine',
  title: 'Delete a routine',
  description:
    'Deletes a routine for good. Workouts trained from it stay with their own copy of the plan. Ask the lifter first.',
  access: 'delete',
  input: z.object({ routine_id: id }),
  async run({ api }, { routine_id }) {
    await api.send('DELETE', `v1/routines/${encodeURIComponent(routine_id)}`);
    return { deleted: routine_id };
  },
});

export const listPrograms = tool({
  name: 'list_programs',
  title: 'List programs',
  description: 'Programs of the lifter and where their runs stand.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    const { programs } = await api.get<{ programs: ApiProgram[] }>('v1/programs');
    return { programs: programs.map((p) => ({ id: p.id, name: p.name, run: runOf(p.run) })) };
  },
});

export const getProgram = tool({
  name: 'get_program',
  title: 'Get a program',
  description: `A program: its weeks (with the effective kind of each), days and slots, the run, and how many changes the lifter made. A long program is long to read: ask for one \`week\`. ${percentNote} ${weekKindNote}`,
  access: 'read',
  input: z.object({
    program_id: id,
    week: z
      .number()
      .int()
      .min(1)
      .optional()
      .describe('Only the slots of this week and what it changes in them (`patches`)'),
  }),
  async run({ api }, { program_id, week }) {
    const program = await api.get<ApiProgram>(`v1/programs/${encodeURIComponent(program_id)}`);
    return withoutEmpty({
      id: program.id,
      name: program.name,
      run: runOf(program.run),
      weeks: programWeeks(program.document),
      document:
        week === undefined || program.document === undefined
          ? program.document
          : documentOfWeek(program.document, week),
      ...percentWeights(program.percent_loads),
      changes: program.changes?.length ?? 0,
    });
  },
});

export const planToday = tool({
  name: 'plan_today',
  title: 'Plan of the day',
  description: `Where the active program run stands (week, its week_kind, day, slots with planned sets), what the week plan puts on the day, and the items of the weekly plan on it (planned_sessions, see get_week_plan). Start that day with start_workout { program_day: true }. ${percentNote} ${weekKindNote}`,
  access: 'read',
  input: z.object({ day: z.iso.date().optional().describe('YYYY-MM-DD; today by default') }),
  async run({ api }, { day }) {
    const plan = await api.get<ApiPlanToday>('v1/plan/today', { day });
    const { percent_loads, ...program } = plan.program ?? {};
    return {
      ...plan,
      program: plan.program === null ? null : { ...program, ...percentWeights(percent_loads) },
      planned_sessions: (plan.planned_sessions ?? []).map(plannedSession),
    };
  },
});

export const planTools = [
  listRoutines,
  getRoutine,
  createRoutine,
  updateRoutine,
  deleteRoutine,
  listPrograms,
  getProgram,
  planToday,
];
