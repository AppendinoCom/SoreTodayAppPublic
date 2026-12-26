import { z } from 'zod';
import { changedProgram, newProgramDocument, programOutline } from '../program-document.js';
import { slotInput } from './slot-input.js';
import { tool } from './tool.js';

/** Writing whole programs: days with their exercises, and weeks that change them. */

const id = z.string().min(1).max(200);
const name = z.string().trim().min(1).max(500);
const effort = z
  .enum(['on', 'off'])
  .describe("Whether sets ask for RIR, whatever the lifter's setting; left out it follows it");

const slot = slotInput.extend({
  weeks: z
    .array(z.number().int().min(1))
    .optional()
    .describe('Only in these weeks (from 1); every week when left out'),
});
const day = z.object({
  id: id.optional().describe('Your own short id, or the one from get_program'),
  name,
  note: z.string().max(2000).optional(),
  slots: z.array(slot).max(100).describe('The exercises in order; none makes a rest day'),
});
const week = z.object({
  label: z.string().max(200).optional().describe('e.g. "Week 4 · Deload"'),
  kind: z.enum(['normal', 'intro', 'deload']).optional(),
  note: z.string().max(5000).optional(),
  patches: z
    .record(z.string(), z.looseObject({}).nullable())
    .optional()
    .describe(
      'What this week changes, by slot id: { "s1": { "sets": [{ "x": 2, "reps": "5", "rir": 3 }] } }. A field replaces the one of the slot, sets as a whole list; null instead of a patch takes it off',
    ),
});

const WEEKS_NOTE =
  'Every week trains all the days; a week differs only by its `patches` (sets, reps, RIR, another exercise) and by slots limited with `weeks`. Give slots an `id` when a week patches them.';

interface ApiProgram {
  id: string;
  name: string;
  document: Record<string, unknown>;
}
const written = (program: ApiProgram) => ({
  id: program.id,
  name: program.name,
  ...programOutline(program.document),
});
const path = (programId: string) => `v1/programs/${encodeURIComponent(programId)}`;

export const createProgram = tool({
  name: 'create_program',
  title: 'Create a program',
  description: `Creates a program: training days in the order they are trained, and weeks. ${WEEKS_NOTE} It is not started: follow_program does that, check_plan tells how it fits the lifter. With client_id a coach writes it into the client's account; write it into your own and use assign_plan to give it to several clients.`,
  access: 'write',
  input: z.object({
    name,
    effort: effort.optional(),
    days: z.array(day).min(1).max(30),
    weeks: z.array(week).max(60).optional().describe('One repeating week when left out'),
  }),
  async run({ api }, program) {
    const document = newProgramDocument(program);
    return written(await api.send<ApiProgram>('POST', 'v1/programs', { document }));
  },
});

export const updateProgram = tool({
  name: 'update_program',
  title: 'Change a program',
  description: `Changes only what is given; read the program with get_program first and keep its ids, or the log of an exercise loses its place in the plan. ${WEEKS_NOTE} What was already trained keeps its own copy.`,
  access: 'write',
  input: z.object({
    program_id: id,
    name: name.optional(),
    effort: effort.nullable().optional(),
    days: z
      .array(day)
      .max(30)
      .optional()
      .describe(
        'Days to change, each whole: its slots replace the ones it had. A new id adds a day',
      ),
    remove_days: z.array(id).max(30).optional().describe('Ids of days to take out'),
    weeks: z
      .array(week.extend({ week: z.number().int().min(1) }))
      .max(60)
      .optional()
      .describe('Weeks to change, by number; a patch replaces the one its slot had'),
    add_weeks: z.array(week).max(60).optional().describe('New weeks after the last one'),
  }),
  async run({ api }, { program_id, ...change }) {
    const { document } = await api.get<ApiProgram>(path(program_id));
    return written(
      await api.send<ApiProgram>('PATCH', path(program_id), {
        document: changedProgram(document, change),
      }),
    );
  },
});

export const deleteProgram = tool({
  name: 'delete_program',
  title: 'Delete a program',
  description:
    'Deletes a program with its run and the changes the lifter made in it, for good. Workouts stay with their own copy of the plan. Ask first; to only stop following it use change_program_run.',
  access: 'delete',
  input: z.object({ program_id: id }),
  async run({ api }, { program_id }) {
    await api.send('DELETE', path(program_id));
    return { deleted: program_id };
  },
});

export const programEditTools = [createProgram, updateProgram, deleteProgram];
