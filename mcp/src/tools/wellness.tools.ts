import { z } from 'zod';
import { withoutEmpty } from '../compact.js';
import { tool } from './tool.js';

type Doc = Record<string, unknown>;

/** A day as `GET /v1/wellness/days` answers it; the contract is api/openapi/openapi.json. */
export interface ApiWellnessDay {
  day: string;
  values: Doc;
  scores: Doc | null;
  check_in: Doc | null;
  /** The day's answer to the Readiness offer; absent without one or from an older API. */
  plan?: { choice: string; level: string; auto: boolean };
}

function nightOf(sleep: unknown) {
  if (typeof sleep !== 'object' || sleep === null) return null;
  const night = sleep as Doc;
  return withoutEmpty({
    asleep_from: night['asleepFrom'],
    asleep_to: night['asleepTo'],
    asleep_minutes: night['asleepMinutes'],
    in_bed_minutes: night['inBedMinutes'],
    deep_minutes: night['deepMinutes'],
    rem_minutes: night['remMinutes'],
    light_minutes: night['lightMinutes'],
    awake_minutes: night['awakeMinutes'],
    awakenings: night['awakenings'],
    source: night['source'],
  });
}

/** A block of the snapshot; empty when the phone's app is older than the block. */
const blockOf = (scores: Doc, name: string): Doc => {
  const block = scores[name];
  return typeof block === 'object' && block !== null ? (block as Doc) : {};
};

function scoresOf(scores: Doc | null) {
  if (scores === null) return null;
  const strain = blockOf(scores, 'strain');
  const load = blockOf(scores, 'load');
  return withoutEmpty({
    sleep: scores['sleep'],
    sleep_needed_minutes: scores['sleepNeeded'],
    readiness: scores['readiness'],
    readiness_band: scores['readinessBand'],
    body_signals_off: scores['bodySignalsOff'] === true ? true : null,
    strain: strain['value'],
    training_load: load['status'],
    training_load_ratio: load['ratio'],
  });
}

function checkInOf(answers: Doc | null) {
  if (answers === null) return null;
  return withoutEmpty({
    soreness: answers['soreness'],
    rested: answers['rested'],
    stress: answers['stress'],
    bedtime: answers['bedtime'],
    wake_time: answers['wakeTime'],
    sleep_quality: answers['sleepQuality'],
    resting_hr: answers['restingHr'],
    hrv: answers['hrv'],
  });
}

function planOf(plan: ApiWellnessDay['plan']) {
  if (plan === undefined) return null;
  return withoutEmpty({
    choice: plan.choice,
    offered: plan.level,
    applied_by_app: plan.auto ? true : null,
  });
}

/** A day trimmed for a model: snake_case, units in the names, nothing empty. */
export function wellnessDay({ day, values, scores, check_in, plan }: ApiWellnessDay) {
  return withoutEmpty({
    day,
    sleep: nightOf(values['sleep']),
    naps_minutes: values['naps'],
    hrv_ms: values['hrv'],
    hrv_kind: values['hrvKind'],
    night_hr_bpm: values['nightHr'],
    day_hr_bpm: values['dayHr'],
    respiratory_rate: values['respiratoryRate'],
    spo2_percent: values['spo2'],
    temperature: values['temperature'],
    temperature_kind: values['temperatureKind'],
    steps: values['steps'],
    active_energy_kcal: values['activeEnergy'],
    vo2max: values['vo2max'],
    scores: scoresOf(scores),
    check_in: checkInOf(check_in),
    plan: planOf(plan),
  });
}

export const getWellness = tool({
  name: 'get_wellness',
  title: 'Get wellness',
  description:
    "The lifter's sleep, body signals and morning check-ins by day, newest first, with the numbers their phone computed: Sleep (0-100), Readiness (1-100, band low/moderate/high), Strain (0-100, the day's training) and training load (the last 7 days against their usual week: below, steady, building, pushing or overreaching; calibrating while the usual week is learned). One day, a range of up to 186 days, or by default the last 7 days. Check-in answers are 1-5: soreness and stress 5 is worst, rested 5 is best. When the lifter answered the day's Readiness offer, plan says what they did that day: choice hold (kept last time's weights), lighter (a lighter session: fewer sets and more reps in reserve, or easier cardio on a cardio-only day), asPlanned (trained as planned), move (moved the day) or rest (rested); offered is what Readiness suggested (hold, lighter, or asPlanned); applied_by_app is true when the app applied it on its own. No plan means no answer that day. Estimates from the lifter's own normal, not medical advice.",
  access: 'read',
  input: z.object({
    day: z.iso.date().optional().describe('One day, YYYY-MM-DD'),
    from: z.iso.date().optional().describe('First day of a range; give it with to'),
    to: z.iso.date().optional().describe('Last day of a range, at most 186 days'),
  }),
  async run({ api }, query) {
    const { days } = await api.get<{ days: ApiWellnessDay[] }>('v1/wellness/days', {
      ...query,
      details: 'strain,load',
    });
    return { days: days.map(wellnessDay) };
  },
});

export const wellnessTools = [getWellness];
