import { useState, type ReactNode } from 'react';
import { useExerciseCatalog } from '../catalog/useExerciseCatalog';
import { Drawer } from '../ui/Overlay';
import { Alternatives } from './Alternatives';
import { ExercisePicker } from './ExercisePicker';
import type { SlotDocument } from './model';
import type { Whole } from './rules';
import { setField, type SlotChange } from './slotPatches';
import { substitutesOf, withSubstitutes } from './substitutes';
import type { Technique } from './techniques';
import { TechniqueSelect, TechniqueText } from './TechniqueSelect';
import { SlotSession } from './SlotSession';
import { useLateEdits } from './useLateEdits';
import { LoadedSets } from './LoadedSets';
import { IntensitySection, SlotModeFields, SlotNotesFields } from './SlotEditorSections';
import { t } from '../text/text';

interface SlotEditorProps {
  open: boolean;
  slot: SlotDocument | null;
  exerciseName: string;
  /** The routine or day it stands in, whose rule it follows without one of its own. */
  whole: Whole;
  onClose: () => void;
  onChange: (slot: SlotDocument) => void;
  /** A change of the exercise as it is by then; it may come once the editor is closed. */
  onLateChange: (slotId: string, change: SlotChange) => void;
  subtitle?: string | undefined;
  /** What ends the editing; "Done" where every change counts at once. */
  footer?: ReactNode;
  /** The named techniques of its program; without them the exercise has none to pick. */
  techniques?: TechniqueChoice | undefined;
  /** Its alternatives in the plan are changed here too. */
  withAlternatives?: boolean | undefined;
}

export interface TechniqueChoice {
  list: Technique[];
  /** Adds one to the program and gives it to the exercise. */
  create: (name: string) => void;
}

/** Escape closes the library over the editor, not both. */
const KEEP_OPEN = () => undefined;

function TechniqueSection({
  slot,
  onChange,
  techniques: { list, create },
}: Pick<SlotEditorProps, 'onChange'> & { slot: SlotDocument; techniques: TechniqueChoice }) {
  const id = slot.technique ?? '';
  return (
    <div>
      <span className="label">{t('Technique')}</span>
      <TechniqueSelect
        techniques={list}
        value={id}
        selectClass="field"
        fieldClass="field"
        onPick={(picked) => onChange(setField('technique', picked)(slot))}
        onCreate={create}
      />
      <TechniqueText techniques={list} id={id} />
    </div>
  );
}

function AlternativesSection({
  slot,
  onChange,
  onPicking,
}: Pick<SlotEditorProps, 'onChange'> & {
  slot: SlotDocument;
  onPicking: (picking: boolean) => void;
}) {
  const usual = useExerciseCatalog().byId.get(slot.exercise ?? '')?.substitution_ids ?? [];
  const [open, setOpen] = useState(false);
  const show = (isOpen: boolean) => {
    setOpen(isOpen);
    onPicking(isOpen);
  };
  return (
    <section>
      <Alternatives
        slot={slot}
        heading="mb-1 flex items-center text-sm font-semibold"
        onChange={(change) => onChange(change(slot))}
        onAdd={() => show(true)}
      />
      <ExercisePicker
        open={open}
        title={t('Add an alternative')}
        onClose={() => show(false)}
        onPick={({ id }) => {
          onChange(withSubstitutes([...substitutesOf(slot, usual), id])(slot));
          show(false);
        }}
      />
    </section>
  );
}

/** What the exercise does: its sets or session, then what is said and may be done instead. */
function SlotParts({
  slot,
  onPicking,
  ...props
}: SlotEditorProps & { slot: SlotDocument; onPicking: (picking: boolean) => void }) {
  const { whole, onChange, onLateChange, techniques } = props;
  const editLater = useLateEdits(({ slotId }, change) => onLateChange(slotId, change));
  return (
    <div className="space-y-5">
      <SlotModeFields slot={slot} whole={whole} onChange={onChange} />
      {slot.input === 'distance' ? (
        <SlotSession
          key={slot.id}
          slot={slot}
          onBuilt={(change) => editLater({ slotId: slot.id }, change)}
        />
      ) : (
        <>
          <LoadedSets slot={slot} onChange={onChange} onPicking={onPicking} />
          <IntensitySection slot={slot} onChange={onChange} />
          {techniques && <TechniqueSection {...{ slot, onChange, techniques }} />}
        </>
      )}
      <SlotNotesFields slot={slot} onChange={onChange} />
      {props.withAlternatives && <AlternativesSection {...{ slot, onChange, onPicking }} />}
    </div>
  );
}

export function SlotEditor(props: SlotEditorProps) {
  const { open, slot, exerciseName, onClose, footer } = props;
  const { subtitle = t('Sets, effort and notes for this exercise') } = props;
  const [picking, setPicking] = useState(false);

  if (!slot) {
    return (
      <Drawer open={open} title={t('Exercise')} onClose={onClose}>
        <div />
      </Drawer>
    );
  }
  return (
    <Drawer
      open={open}
      title={exerciseName}
      subtitle={subtitle}
      onClose={picking ? KEEP_OPEN : onClose}
      footer={
        footer ?? (
          <button type="button" className="btn btn-primary" onClick={onClose}>
            {t('Done')}
          </button>
        )
      }
    >
      <SlotParts {...props} slot={slot} onPicking={setPicking} />
    </Drawer>
  );
}
