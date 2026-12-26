import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';
import { toolClient, type Answer, type ToolClient } from './testing/tool-client.js';

let under: ApiUnderTest;
let coach: ToolClient;
let client: ToolClient;
let clientUserId: string;

beforeAll(async () => {
  under = await startApiUnderTest();
  const [coachLifter, clientLifter] = [await under.lifter(), await under.lifter()];
  clientUserId = clientLifter.userId;
  coach = await toolClient(under, coachLifter.writeKey);
  client = await toolClient(under, clientLifter.writeKey);
  const { member_id } = await client.call('get_coach_profile');
  const asked = await coach.call('request_coaching', { member_id });
  await client.call('accept_coach_request', { relationship_id: asked['id'] });
});
afterAll(async () => {
  await Promise.all([coach.close(), client.close()]);
  await under.api.close();
});

const bench = { id: 'bench', exercise: 'lib.bench-press', sets: [{ x: 3, reps: '8-10', rir: 2 }] };
const program = {
  name: 'Upper Lower',
  days: [
    { id: 'upper', name: 'Upper', slots: [bench] },
    { id: 'lower', name: 'Lower', slots: [{ exercise: 'lib.squat', sets: [{ x: 3, reps: '5' }] }] },
  ],
  weeks: [
    { label: 'Week 1' },
    { kind: 'deload', patches: { bench: { sets: [{ x: 2, reps: '8', rir: 4 }] } } },
  ],
};
const slotsOf = (plan: Answer) =>
  ((plan['document'] as { days: { slots: Answer[] }[] }).days[0]?.slots ?? []) as Answer[];

describe('programs written through MCP', () => {
  it('creates a program with weeks, changes a day of it and deletes it', async () => {
    const made = await coach.call('create_program', program);
    expect(made).toMatchObject({ name: 'Upper Lower', weeks: 2, days: [{ id: 'upper' }, {}] });
    const programId = made['id'];

    const deload = await coach.call('get_program', { program_id: programId, week: 2 });
    expect(deload).toMatchObject({ weeks: [{ kind: 'normal' }, { kind: 'deload' }] });

    const changed = await coach.call('update_program', {
      program_id: programId,
      days: [{ id: 'upper', name: 'Upper A', slots: [bench, { exercise: 'lib.dip' }] }],
      add_weeks: [{ label: 'Week 3' }],
    });
    expect(changed).toMatchObject({ weeks: 3, days: [{ name: 'Upper A' }, { name: 'Lower' }] });
    const read = await coach.call('get_program', { program_id: programId });
    expect(slotsOf(read).map(({ exercise }) => exercise)).toEqual(['lib.bench-press', 'lib.dip']);

    await coach.call('delete_program', { program_id: programId });
    await expect(coach.call('get_program', { program_id: programId })).rejects.toThrow('404');
  });

  it('follows a program, pauses it, trains another day next and stops', async () => {
    const { id } = await coach.call('create_program', { ...program, name: 'Own' });
    const run = await coach.call('follow_program', { program_id: id });
    expect(run).toMatchObject({ program: 'Own', cycle: 1, active: true, paused: false });
    await coach.call('train_program_day_next', {
      program_id: id,
      week_number: 1,
      day_id: 'lower',
    });
    expect(await coach.call('plan_today')).toMatchObject({ program: { day_id: 'lower' } });

    const change = (action: string) => coach.call('change_program_run', { program_id: id, action });
    expect(await change('pause')).toMatchObject({ paused: true });
    expect(await change('resume')).toMatchObject({ paused: false });
    expect(await change('stop')).toEqual({ stopped: id });
    expect(await coach.call('list_programs')).toMatchObject({
      programs: [{ id, run: { active: false } }],
    });
  });
});

describe('a coach giving a plan', () => {
  it('copies a program to a client, starts it there and sees it in the overview', async () => {
    const made = await coach.call('create_program', { ...program, name: 'For clients' });
    const given = await coach.call('assign_plan', {
      program_id: made['id'],
      client_user_ids: [clientUserId],
    });
    const [result] = given['results'] as { client_user_id: string; program_ids: string[] }[];
    expect(result).toMatchObject({ client_user_id: clientUserId, programs: 1 });
    await coach.call('follow_program', {
      client_id: clientUserId,
      program_id: result?.program_ids[0],
    });
    const summary = await coach.call('get_coach_overview', { client_user_id: clientUserId });
    expect(summary).toMatchObject({ program: { name: 'For clients', week: 1 } });
  });

  it('changes a private note', async () => {
    const about = { client_user_id: clientUserId };
    const note = await coach.call('write_private_client_note', { ...about, body: 'Knee' });
    await coach.call('write_private_client_note', {
      ...about,
      note_id: note['id'],
      body: 'Left knee',
    });
    expect(await coach.call('list_private_client_notes', about)).toMatchObject({
      notes: [{ body: 'Left knee' }],
    });
  });
});
