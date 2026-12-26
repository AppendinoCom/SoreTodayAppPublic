import { useState } from 'react';
import type { EquipmentCatalogue, Gym } from '../../api/types';
import {
  draftOf,
  EMPTY_DRAFT,
  inputOf,
  sameDraft,
  weightKindsOf,
  withPreset,
  type GymDraft,
  type GymPreset,
} from '../../gyms/equipment';

/** A gym while it is being changed; nothing is kept until it is saved. */
export function useGymEditor(gym: Gym | null, catalogue: EquipmentCatalogue) {
  const [saved] = useState(() => (gym ? draftOf(gym) : EMPTY_DRAFT));
  const [draft, setDraft] = useState(saved);
  return {
    draft,
    dirty: !sameDraft(draft, saved),
    kinds: weightKindsOf(catalogue.categories, draft.items),
    input: () => inputOf(draft),
    change: (part: Partial<GymDraft>) => setDraft((now) => ({ ...now, ...part })),
    startFrom: (preset: GymPreset) => setDraft((now) => withPreset(now, preset, catalogue.presets)),
  };
}
