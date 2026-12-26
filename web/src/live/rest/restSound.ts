import type { TimerBeep } from '../../prefs/appPrefs';
import { beepFor, type Beep, type RestTimer } from './restTimer';

/**
 * The beeps of a rest running out. They are handed to the browser's audio clock ahead of time: a
 * page in the background has its own timers slowed down, the sound is on time regardless.
 */

/** Pitch and length of each beep, those of the app (`beep_wave.dart`). */
const TONE: Record<Beep, { hertz: number; seconds: number }> = {
  tick: { hertz: 800, seconds: 0.11 },
  lastTick: { hertz: 1000, seconds: 0.13 },
  end: { hertz: 1200, seconds: 0.52 },
};
const LONGEST_COUNTDOWN = 10;
const VOLUME = 0.6;

export interface DueBeep {
  beep: Beep;
  /** From now, in seconds. */
  inSeconds: number;
}

/** The beeps still to come of a rest that ends at `endsAt`; none for one long over. */
export function beepsUntil(endsAt: number, now: number, setting: TimerBeep): DueBeep[] {
  return Array.from({ length: LONGEST_COUNTDOWN + 1 }, (_, left) => ({
    beep: beepFor(setting, left),
    inSeconds: (endsAt - now) / 1000 - left,
  })).filter((due): due is DueBeep => due.beep !== null && due.inSeconds >= 0);
}

interface Playing {
  node: OscillatorNode;
  from: number;
}

/** What sounds here: the rest between sets, and the parts of a cardio session. */
export type SoundOf = 'rest' | 'parts';

export class RestSound {
  private context: AudioContext | null = null;
  /** The beeps not over yet and when each begins, on the audio clock. */
  private readonly due: Record<SoundOf, Playing[]> = { rest: [], parts: [] };

  /** Browsers let a page sound only after a press: called from one. */
  unlock(): void {
    if (typeof AudioContext === 'undefined') return;
    this.context ??= new AudioContext();
    if (this.context.state === 'suspended') void this.context.resume();
  }

  /** Replaces what is still to sound with the beeps of this rest. */
  follow(timer: RestTimer | null, setting: TimerBeep, now: number): void {
    this.schedule('rest', timer ? beepsUntil(timer.endsAt, now, setting) : []);
  }

  /** Replaces what of `of` is still to sound. */
  schedule(of: SoundOf, beeps: readonly DueBeep[]): void {
    const { context } = this;
    if (!context) return;
    // The beep sounding right now rings out: the end of the rest is one.
    for (const { node, from } of this.due[of]) if (from > context.currentTime) node.stop();
    this.due[of] = beeps.map((beep) => this.play(context, beep));
  }

  private play(context: AudioContext, { beep, inSeconds }: DueBeep): Playing {
    const { hertz, seconds } = TONE[beep];
    const from = context.currentTime + inSeconds;
    const node = context.createOscillator();
    const volume = context.createGain();
    node.frequency.value = hertz;
    volume.gain.setValueAtTime(0, from);
    volume.gain.linearRampToValueAtTime(VOLUME, from + 0.01);
    volume.gain.setValueAtTime(VOLUME, from + seconds - 0.03);
    volume.gain.linearRampToValueAtTime(0, from + seconds);
    node.connect(volume).connect(context.destination);
    node.start(from);
    node.stop(from + seconds);
    return { node, from };
  }
}
