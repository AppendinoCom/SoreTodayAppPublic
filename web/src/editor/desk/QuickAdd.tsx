import { useId, useState, type KeyboardEvent, type ReactNode } from 'react';
import type { CatalogExercise } from '../../api/types';
import { ExerciseThumb } from '../../catalog/ExercisePicture';
import { muscleWord } from '../../catalog/shownWords';
import { searchCatalog } from '../../catalog/search';
import { cn } from '../../ui/cn';
import { useDesk } from './useDesk';
import { t } from '../../text/text';

const SHOWN = 6;

function Option({
  id,
  active,
  onPick,
  children,
}: {
  id: string;
  active: boolean;
  onPick: () => void;
  children: ReactNode;
}) {
  return (
    <li
      id={id}
      role="option"
      aria-selected={active}
      className={cn(
        'flex cursor-pointer items-center gap-2.5 rounded-control px-1.5 py-1 text-[13px] hover:bg-hover',
        active && 'bg-hover',
      )}
      // The press must not take the focus from the field before the click lands.
      onMouseDown={(event) => event.preventDefault()}
      onClick={onPick}
    >
      {children}
    </li>
  );
}

function FoundExercise({ exercise }: { exercise: CatalogExercise }) {
  return (
    <>
      <ExerciseThumb exercise={exercise} className="h-7 w-7" />
      <span className="truncate">{exercise.name}</span>
      <span className="ml-auto shrink-0 text-xs text-mu">
        {exercise.primary_muscles.map(muscleWord).join(', ')}
      </span>
    </>
  );
}

/** What is typed, what it finds and which of it the arrows stand on. */
function useQuickSearch(onAdd: (exercise: CatalogExercise) => void, onCreate: (n: string) => void) {
  const { catalog } = useDesk();
  const [text, setText] = useState('');
  const [at, setAt] = useState(0);
  const name = text.trim();
  const found = name === '' ? [] : searchCatalog(catalog.exercises, name, SHOWN);
  const choices = found.length + (name === '' ? 0 : 1);
  return {
    ...{ text, name, at, found, choices },
    type: (next: string) => {
      setText(next);
      setAt(0);
    },
    step: (by: number) => setAt((at + by + choices) % choices),
    pick: (index: number) => {
      const exercise = found[index];
      if (exercise) onAdd(exercise);
      else if (name !== '') onCreate(name);
      setText('');
      setAt(0);
    },
  };
}

/**
 * An empty row at the end of the day: a name typed into it finds an exercise of the library or
 * makes a new one. It holds nothing until then, a plan has no exercise without a name.
 */
export function QuickAdd({
  onAdd,
  onCreate,
  onClose,
}: {
  onAdd: (exercise: CatalogExercise) => void;
  onCreate: (name: string) => void;
  onClose: () => void;
}) {
  const listId = useId();
  const search = useQuickSearch(onAdd, onCreate);
  const { name, at, found, choices } = search;
  const onKeyDown = (event: KeyboardEvent) => {
    const step = { ArrowDown: 1, ArrowUp: -1 }[event.key];
    if (step !== undefined && choices > 0) search.step(step);
    else if (event.key === 'Enter' && choices > 0) search.pick(at);
    else if (event.key === 'Escape') onClose();
    else return;
    event.preventDefault();
  };
  return (
    <div className="border-b border-line py-2 pl-6">
      <input
        autoFocus
        className="cell-field cell-field-boxed max-w-md"
        role="combobox"
        aria-label={t('Name of the exercise to add')}
        aria-expanded={choices > 0}
        aria-controls={listId}
        aria-activedescendant={choices > 0 ? `${listId}-${at}` : undefined}
        placeholder={t('Type the name of an exercise')}
        value={search.text}
        onChange={(event) => search.type(event.target.value)}
        onBlur={() => name === '' && onClose()}
        onKeyDown={onKeyDown}
      />
      <ul id={listId} role="listbox" aria-label={t('Exercises')} className="mt-1 max-w-md">
        {found.map((exercise, index) => (
          <Option
            key={exercise.id}
            id={`${listId}-${index}`}
            active={index === at}
            onPick={() => search.pick(index)}
          >
            <FoundExercise exercise={exercise} />
          </Option>
        ))}
        {name !== '' && (
          <Option
            id={`${listId}-${found.length}`}
            active={at === found.length}
            onPick={() => search.pick(found.length)}
          >
            <span className="py-0.5 text-mu">{t('New exercise “{name}”', { name })}</span>
          </Option>
        )}
      </ul>
    </div>
  );
}
