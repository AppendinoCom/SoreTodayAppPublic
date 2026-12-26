import { newId, type Loose, type ProgramDocument, type SlotDocument } from './model';
import { setField } from './slotPatches';

/** A named way to do the last sets ("Myo-reps") and what it means. */
export interface Technique extends Loose {
  id: string;
  name: string;
  description?: string;
}

export const programTechniques = (program: ProgramDocument): Technique[] =>
  (Array.isArray(program.techniques) ? program.techniques : []) as Technique[];

function withTechniques(program: ProgramDocument, techniques: Technique[]): ProgramDocument {
  const next: ProgramDocument = { ...program };
  if (techniques.length === 0) delete next.techniques;
  else next.techniques = techniques;
  return next;
}

export function addTechnique(program: ProgramDocument, name: string, id = newId()) {
  return withTechniques(program, [...programTechniques(program), { id, name }]);
}

/** The program with one more technique, and the change that makes an exercise use it. */
export function withNewTechnique(program: ProgramDocument, name: string) {
  const id = newId();
  return { program: addTechnique(program, name.trim(), id), use: setField('technique', id) };
}

export function updateTechnique(
  program: ProgramDocument,
  id: string,
  change: { name?: string; description?: string },
): ProgramDocument {
  return withTechniques(
    program,
    programTechniques(program).map((technique) => {
      if (technique.id !== id) return technique;
      const next: Technique = { ...technique, ...change };
      if (!next.description?.trim()) delete next.description;
      return next;
    }),
  );
}

function withoutTechnique<T extends Loose>(fields: T, id: string): T {
  if (fields.technique !== id) return fields;
  const next = { ...fields };
  delete next.technique;
  return next;
}

/** Takes a technique out of the program and off every exercise, in every week, that names it. */
export function removeTechnique(program: ProgramDocument, id: string): ProgramDocument {
  const days = program.days.map((day) =>
    day.slots
      ? { ...day, slots: day.slots.map((slot): SlotDocument => withoutTechnique(slot, id)) }
      : day,
  );
  const weeks = program.weeks?.map((week) => {
    if (!week.patches) return week;
    const patches = Object.entries(week.patches)
      .map(([slotId, patch]) => [slotId, withoutTechnique(patch, id)] as const)
      .filter(([, patch]) => Object.keys(patch).length > 0);
    const next = { ...week, patches: Object.fromEntries(patches) };
    if (patches.length === 0) delete (next as { patches?: unknown }).patches;
    return next;
  });
  const kept = programTechniques(program).filter((technique) => technique.id !== id);
  return withTechniques({ ...program, days, ...(weeks ? { weeks } : {}) }, kept);
}

/** In how many exercises of the program's days a technique is used. */
export const techniqueUses = (program: ProgramDocument, id: string): number =>
  program.days
    .flatMap((day) => day.slots ?? [])
    .filter(
      (slot) =>
        slot.technique === id ||
        (program.weeks ?? []).some((week) => week.patches?.[slot.id]?.technique === id),
    ).length;
