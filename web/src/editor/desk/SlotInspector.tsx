import { ArrowLeftRight, CalendarRange, X } from 'lucide-react';
import { useState } from 'react';
import { ExerciseImage } from '../../catalog/ExercisePicture';
import { equipmentWord, muscleWord } from '../../catalog/shownWords';
import type { SlotDocument } from '../model';
import { takesPercent, usesPercent } from '../percent';
import { SlotSession } from '../SlotSession';
import { reachLabel } from '../reach';
import type { OnSlotChange } from '../slotPatches';
import { Alternatives } from '../Alternatives';
import { IntensityRows } from './IntensityRows';
import { PercentMaxField, PercentOpener } from './PercentFields';
import { WarmupRows, WorkingRows } from './SetRows';
import {
  InputModeField,
  NoteFields,
  ProgressionField,
  SupersetFields,
  TechniqueField,
} from './SlotFields';
import { useDesk } from './useDesk';
import { inSentence, t } from '../../text/text';

function ExerciseHead({ slot }: { slot: SlotDocument }) {
  const desk = useDesk();
  const exercise = desk.exerciseOf(slot);
  const facts = [
    ...(exercise?.primary_muscles ?? []).map(muscleWord),
    ...(exercise?.equipment ?? []).map(equipmentWord),
  ];
  return (
    <>
      <ExerciseImage key={slot.exercise} exercise={exercise} />
      <div className="mt-2 flex items-start gap-2">
        <div className="min-w-0 flex-1">
          <h2 className="text-[15px] font-semibold leading-snug">{desk.nameOf(slot)}</h2>
          <p className="text-xs text-mu">
            {facts.join(' · ')}
            {exercise?.video_url && (
              <>
                {facts.length > 0 && ' · '}
                <a
                  className="link"
                  href={exercise.video_url}
                  target="_blank"
                  rel="noreferrer noopener"
                >
                  {t('Video')}
                </a>
              </>
            )}
          </p>
        </div>
        <button
          type="button"
          className="btn btn-ghost btn-icon wide:hidden"
          aria-label={t('Close the details')}
          onClick={() => desk.setDetailOpen(false)}
        >
          <X size={16} />
        </button>
      </div>
    </>
  );
}

/** What to do: the sets of a lift, or the session of a cardio exercise built from blocks. */
function Prescription({
  slot,
  onChange,
  onPickMax,
}: {
  slot: SlotDocument;
  onChange: OnSlotChange;
  onPickMax: () => void;
}) {
  const desk = useDesk();
  const [opened, setOpened] = useState(false);
  if (slot.input === 'distance')
    return (
      <>
        <h3 className="desk-label">{t('Session')}</h3>
        <SlotSession
          key={`${desk.dayId}-${slot.id}`}
          slot={slot}
          onBuilt={(change) => desk.editSlotLater(slot, change)}
        />
      </>
    );
  const inPercent = takesPercent(slot) && (opened || usesPercent(slot));
  return (
    <>
      <WorkingRows {...{ slot, onChange, inPercent }} startsHere={opened} />
      {inPercent && <PercentMaxField {...{ slot, onChange, onPickMax }} />}
      {!inPercent && takesPercent(slot) && <PercentOpener onOpen={() => setOpened(true)} />}
      <WarmupRows {...{ slot, onChange, inPercent }} />
      <IntensityRows slot={slot} onChange={onChange} />
      <TechniqueField slot={slot} onChange={onChange} />
    </>
  );
}

/** Everything an exercise prescribes, changed in the weeks picked over the table. */
export function SlotInspector({
  slot,
  onReplace,
  onPickMax,
  onAddAlternative,
  onRounds,
}: {
  slot: SlotDocument;
  onReplace: () => void;
  onPickMax: () => void;
  onAddAlternative: () => void;
  onRounds: () => void;
}) {
  const desk = useDesk();
  const name = desk.nameOf(slot);
  const onChange: OnSlotChange = (change, what, key) =>
    desk.editSlot(slot.id, change, t('{change} of {name}', { change: what, name }), key);
  return (
    <div key={slot.id}>
      <ExerciseHead slot={slot} />
      <div className="mt-2 flex flex-wrap gap-2">
        <button type="button" className="btn btn-secondary btn-sm" onClick={onReplace}>
          <ArrowLeftRight size={13} /> {t('Replace')}
        </button>
        {desk.weekCount > 1 && (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            aria-pressed={desk.across}
            onClick={() => desk.setAcross(!desk.across)}
          >
            <CalendarRange size={13} />{' '}
            {desk.across
              ? t('Back to the day')
              : t('Across {unit, select, Cycle{cycles} other{weeks}}', { unit: desk.unit })}
          </button>
        )}
      </div>
      {desk.weekCount > 1 && (
        <p className="mt-2 text-xs text-mu">
          {t('Changes go to: {weeks}', {
            weeks: inSentence(reachLabel(desk.reach, desk.week, desk.unit)),
          })}
        </p>
      )}
      <Prescription slot={slot} onChange={onChange} onPickMax={onPickMax} />
      <SupersetFields slot={slot} onRounds={onRounds} />
      <h3 className="desk-label">{t('Logging and progress')}</h3>
      <InputModeField slot={slot} onChange={onChange} />
      <ProgressionField slot={slot} onChange={onChange} />
      <NoteFields slot={slot} onChange={onChange} />
      <Alternatives slot={slot} onChange={onChange} onAdd={onAddAlternative} />
    </div>
  );
}
