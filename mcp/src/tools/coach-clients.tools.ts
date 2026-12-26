import { randomUUID } from 'node:crypto';
import { z } from 'zod';
import { tool } from './tool.js';

/** docs/adr/0005-coach-features.md: day notes, the client overview and private notes. */
const day = z.iso.date().describe('Calendar day, YYYY-MM-DD');
const clientUser = z
  .uuid()
  .describe('The client’s user_id, from list_coach_relationships or get_coach_overview');

export const listDayNotes = tool({
  name: 'list_day_notes',
  title: 'List day notes from the coach',
  description:
    'The coach’s notes for the lifter’s days between two days (at most 62), with when the lifter read each. A coach reads a client’s by passing client_id.',
  access: 'read',
  input: z.object({ from: day, to: day }),
  async run({ api }, query) {
    return api.get<Record<string, unknown>>('v1/day-notes', query);
  },
});

export const writeDayNote = tool({
  name: 'write_day_note',
  title: 'Write a note for a client’s day',
  description:
    'As a coach, with client_id: writes or changes a note for one calendar day of the client, or for one planned session of that day. The client sees it on Today and in the week plan, also offline; a changed text counts as unread again.',
  access: 'write',
  input: z.object({
    id: z.string().min(1).max(200).optional().describe('Note id to change; new note when left out'),
    day,
    body: z.string().trim().min(1).max(2000),
    planned_session_id: z
      .string()
      .min(1)
      .max(200)
      .nullable()
      .optional()
      .describe('The planned session of that day the note is about; the whole day when left out'),
  }),
  async run({ api }, { id, ...note }) {
    return api.send<Record<string, unknown>>(
      'PUT',
      `v1/day-notes/${encodeURIComponent(id ?? randomUUID())}`,
      note,
    );
  },
});

export const deleteDayNote = tool({
  name: 'delete_day_note',
  title: 'Delete a note for a client’s day',
  description: 'As a coach, with client_id: deletes one of the notes written for the client.',
  access: 'write',
  input: z.object({ id: z.string().min(1).max(200) }),
  async run({ api }, { id }) {
    await api.send('DELETE', `v1/day-notes/${encodeURIComponent(id)}`);
    return { deleted: id };
  },
});

export const markDayNoteRead = tool({
  name: 'mark_day_note_read',
  title: 'Mark a coach’s note read',
  description: 'As the client: marks the coach’s note read; the coach sees when.',
  access: 'write',
  input: z.object({ id: z.string().min(1).max(200) }),
  async run({ api }, { id }) {
    return api.send<Record<string, unknown>>('POST', `v1/day-notes/${encodeURIComponent(id)}/read`);
  },
});

export const getCoachOverview = tool({
  name: 'get_coach_overview',
  title: 'Overview of the clients',
  description:
    'As a coach: every active client (or one, with client_user_id) with their last workout, workouts done against planned this week, records this week, program, week and whether it ends soon, and an activity feed of finished and missed sessions of the last 14 days. Numbers follow the app’s rules. No health data.',
  access: 'read',
  input: z.object({ client_user_id: clientUser.optional() }),
  async run({ api }, { client_user_id }) {
    return api.get<Record<string, unknown>>(
      client_user_id === undefined ? 'v1/coach/overview' : `v1/coach/clients/${client_user_id}`,
    );
  },
});

export const getClientCalendar = tool({
  name: 'get_client_calendar',
  title: 'A client’s calendar',
  description:
    'As a coach: a client’s workouts (done or not), planned sessions and the coach’s day notes between two days (at most 62).',
  access: 'read',
  input: z.object({ client_user_id: clientUser, from: day, to: day }),
  async run({ api }, { client_user_id, ...query }) {
    return api.get<Record<string, unknown>>(`v1/coach/clients/${client_user_id}/calendar`, query);
  },
});

export const listClientNotes = tool({
  name: 'list_private_client_notes',
  title: 'List private notes about a client',
  description: 'As a coach: the notes you keep about a client. The client never sees them.',
  access: 'read',
  input: z.object({ client_user_id: clientUser }),
  async run({ api }, { client_user_id }) {
    return api.get<Record<string, unknown>>(`v1/coach/clients/${client_user_id}/notes`);
  },
});

export const writeClientNote = tool({
  name: 'write_private_client_note',
  title: 'Write a private note about a client',
  description: 'As a coach: keeps a note about a client that only you see, or changes one.',
  access: 'write',
  input: z.object({
    client_user_id: clientUser,
    note_id: z.uuid().optional().describe('The note to change; a new one when left out'),
    body: z.string().trim().min(1).max(4000),
  }),
  async run({ api }, { client_user_id, note_id, body }) {
    const notes = `v1/coach/clients/${client_user_id}/notes`;
    return note_id === undefined
      ? api.send<Record<string, unknown>>('POST', notes, { body })
      : api.send<Record<string, unknown>>('PATCH', `${notes}/${note_id}`, { body });
  },
});

export const deleteClientNote = tool({
  name: 'delete_private_client_note',
  title: 'Delete a private note about a client',
  description: 'As a coach: deletes one of your private notes about a client.',
  access: 'write',
  input: z.object({ client_user_id: clientUser, note_id: z.uuid() }),
  async run({ api }, { client_user_id, note_id }) {
    await api.send('DELETE', `v1/coach/clients/${client_user_id}/notes/${note_id}`);
    return { deleted: note_id };
  },
});

const id = z.string().min(1).max(200);

export const assignPlan = tool({
  name: 'assign_plan',
  title: 'Give a plan to clients',
  description:
    'As a coach: copies one of your own programs, some of your routines or a routine folder into the accounts of one or more clients at once. Name exactly one of program_id, routine_ids, folder_id. Giving the same plan again updates the client’s copy. A program is not started by it: follow_program with client_id does that.',
  access: 'write',
  input: z.object({
    client_user_ids: z.array(clientUser).min(1).max(100),
    program_id: id.optional(),
    routine_ids: z.array(id).min(1).max(100).optional(),
    folder_id: id.optional(),
  }),
  async run({ api }, { client_user_ids, program_id, routine_ids, folder_id }) {
    return api.send<Record<string, unknown>>('POST', 'v1/coach/assign', {
      client_ids: client_user_ids,
      ...{ program: program_id, routines: routine_ids, folder: folder_id },
    });
  },
});

export const coachClientTools = [
  assignPlan,
  listDayNotes,
  writeDayNote,
  deleteDayNote,
  markDayNoteRead,
  getCoachOverview,
  getClientCalendar,
  listClientNotes,
  writeClientNote,
  deleteClientNote,
];
