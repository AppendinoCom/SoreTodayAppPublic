import { z } from 'zod';
import { tool } from './tool.js';

const programId = z
  .string()
  .min(1)
  .max(200)
  .describe('The program whose run it is (list_programs)');
const position = z.object({
  week_number: z.number().int().min(1),
  day_id: z.string().min(1).describe('A day id of the program (get_program)'),
});
const path = (programId: string, rest: string) =>
  `v1/program-runs/${encodeURIComponent(programId)}/${rest}`;

const leftoverNote =
  'leftover is set when the week up next began in an earlier calendar week of the lifter and has days left; its prompt says what the app does about it (ask, carried_on, skip_rest, none). Skipped days are not trained: they never count as done.';

export const listRunDays = tool({
  name: 'list_program_run_days',
  title: 'Days of a program run',
  description: `Every day of the run's current cycle with its status (planned, up_next, in_progress, done, skipped, rest), the day up next and the leftover of a week. ${leftoverNote}`,
  access: 'read',
  input: z.object({ program_id: programId }),
  async run({ api }, { program_id }) {
    return api.get<Record<string, unknown>>(path(program_id, 'days'));
  },
});

export const skipRunDay = tool({
  name: 'skip_program_day',
  title: 'Skip a day of a program run',
  description: `Skips a training day of the run that is neither done nor skipped, or with scope rest_of_week that day and every open day after it in its week ("start week 7"). Up next moves on; at the end of the program the cycle is then done. Returns the days and which were skipped, for unskip_program_days. A client managed by a coach may skip their own days; a coach may skip for a client. ${leftoverNote}`,
  access: 'write',
  input: position.extend({
    program_id: programId,
    scope: z.enum(['day', 'rest_of_week']).default('day'),
  }),
  async run({ api }, { program_id, ...body }) {
    return api.send<Record<string, unknown>>('POST', path(program_id, 'skip'), body);
  },
});

export const unskipRunDays = tool({
  name: 'unskip_program_days',
  title: 'Train skipped days anyway',
  description:
    'Takes skips back: the days become open again ("Do it anyway", or an undo). carry_on (default true) also answers the leftover question of their week with "carry on", so the app does not ask again; pass false to undo a skip and put the question back.',
  access: 'write',
  input: z.object({
    program_id: programId,
    days: z.array(position).min(1).max(50),
    carry_on: z.boolean().default(true),
  }),
  async run({ api }, { program_id, ...body }) {
    return api.send<Record<string, unknown>>('POST', path(program_id, 'unskip'), body);
  },
});

interface ApiRun {
  program_id: string;
  program_name: string;
  cycle: number;
  is_active: boolean;
  started_at: string;
  paused_at: string | null;
  next_week_number: number | null;
  next_day_id: string | null;
}

const runOf = (run: ApiRun) => ({
  program_id: run.program_id,
  program: run.program_name,
  cycle: run.cycle,
  active: run.is_active,
  paused: run.paused_at !== null,
  started_at: run.started_at,
  next: run.next_day_id === null ? null : { week: run.next_week_number, day_id: run.next_day_id },
});

export const followProgram = tool({
  name: 'follow_program',
  title: 'Follow a program',
  description:
    'Makes a program the one being followed: starts it, or goes on where it was left. new_cycle starts it again from its first day; what was logged stays. One program is followed at a time, the one before keeps its place. With client_id a coach starts it for the client.',
  access: 'write',
  input: z.object({
    program_id: programId,
    start_day: z.iso.date().optional().describe('YYYY-MM-DD, may lie ahead; today by default'),
    new_cycle: z.boolean().optional(),
  }),
  async run({ api }, { new_cycle, ...start }) {
    const body = { ...start, ...(new_cycle !== undefined && { restart: new_cycle }) };
    return runOf(await api.send<ApiRun>('POST', 'v1/program-runs', body));
  },
});

export const changeProgramRun = tool({
  name: 'change_program_run',
  title: 'Pause, resume or stop a program',
  description:
    'pause: the plan waits, up next stays; resume: goes on; stop: the program is no longer followed and keeps its place for follow_program. Nothing logged is lost.',
  access: 'write',
  input: z.object({ program_id: programId, action: z.enum(['pause', 'resume', 'stop']) }),
  async run({ api }, { program_id, action }) {
    const run = `v1/program-runs/${encodeURIComponent(program_id)}`;
    if (action === 'stop') {
      await api.send('DELETE', run);
      return { stopped: program_id };
    }
    return runOf(await api.send<ApiRun>('PATCH', run, { paused: action === 'pause' }));
  },
});

export const trainDayNext = tool({
  name: 'train_program_day_next',
  title: 'Train this program day next',
  description:
    'Puts a day of the followed program up next, whatever its place; a skipped day is taken back first. start_workout { program_day: true } then starts it.',
  access: 'write',
  input: position.extend({ program_id: programId }),
  async run({ api }, { program_id, ...body }) {
    return api.send<Record<string, unknown>>('POST', path(program_id, 'next'), body);
  },
});

export const programRunTools = [
  followProgram,
  changeProgramRun,
  listRunDays,
  trainDayNext,
  skipRunDay,
  unskipRunDays,
];
