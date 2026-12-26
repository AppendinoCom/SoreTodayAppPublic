import { Plus } from 'lucide-react';
import type { CSSProperties, ReactNode } from 'react';
import type { LiveExercise, LiveSet } from '../../../api/types';
import { addableType, sectionsOf, type SetSection } from '../../../live/sets/sections';
import { columnsOf, fieldsOf, type SetField } from '../../../live/sets/setEntry';
import { currentLine } from '../../../live/types';
import { useDesktop } from '../../../ui/useDesktop';
import { useLivePage } from '../livePageContext';
import { SetRow } from './SetRow';
import { planText } from '../../../text/planTexts';
import { t } from '../../../text/text';

/**
 * What the columns of the sets hold. On a computer it shares the line under the name of the
 * exercise, so a whole workout fits a screen.
 */
export function SetHeads({ columns }: { columns: readonly (SetField | null)[] }) {
  return (
    <div
      aria-hidden
      className="set-row set-heads"
      style={{ '--fields': columns.length } as CSSProperties}
    >
      <span />
      <span className="set-goal">
        <span className="lg:invisible">{t('Target · last')}</span>
        <span className="hidden lg:block">{t('Last time')}</span>
      </span>
      {columns.map((field, at) => (
        <span key={at} className="text-center">
          {field?.head}
        </span>
      ))}
    </div>
  );
}

function SectionRows({
  exercise,
  section,
  columns,
  addable,
}: {
  exercise: LiveExercise;
  section: SetSection;
  columns: readonly (SetField | null)[];
  addable: LiveSet['type'] | null;
}) {
  const { openMovement } = useLivePage();
  const current = currentLine(exercise);
  return (
    <div role="group" aria-label={section.title} className="set-group">
      {section.id === 'extension' && (
        <p className="set-section">
          {exercise.technique ? (
            <button type="button" className="link" onClick={() => openMovement(exercise)}>
              {planText(exercise.technique.name)}
            </button>
          ) : (
            section.title
          )}
        </p>
      )}
      <ol>
        {section.lines.map((line) => (
          <SetRow
            key={`${line.type}-${line.set_index}`}
            {...{ exercise, line, columns, addable }}
            current={line === current}
          />
        ))}
      </ol>
    </div>
  );
}

const ADD: Record<string, string> = {
  warmup: t('Add warm-up'),
  drop: t('Add drop set'),
  partial: t('Add partials'),
  hold: t('Add hold'),
  myoRep: t('Add myo-rep set'),
};

/**
 * All the sets of an exercise, planned and added, in one table to fill in. What may be added stands
 * on one line below it, with `after` at its end.
 */
export function SetTable({ exercise, after }: { exercise: LiveExercise; after?: ReactNode }) {
  const { units, workout, allowExtraSets, training } = useLivePage();
  const isDesktop = useDesktop();
  const columns = isDesktop ? columnsOf(exercise, units) : fieldsOf(exercise, units);
  const sections = sectionsOf(exercise.lines).map((section) => ({
    section,
    addable: addableType(exercise, section, workout, allowExtraSets),
  }));
  const types = sections.flatMap(({ addable }) => (addable === null ? [] : [addable]));
  const adds = [...types.filter((type) => !ADD[type]), ...types.filter((type) => ADD[type])];
  return (
    <div>
      {!isDesktop && <SetHeads columns={columns} />}
      {sections.map((each) => (
        <SectionRows key={each.section.id} {...{ exercise, columns, ...each }} />
      ))}
      <div className="flex flex-wrap items-center gap-x-4">
        {adds.map((type) => (
          <button
            key={type}
            type="button"
            className="set-add"
            onClick={() => training.addSet(exercise, type)}
          >
            <Plus size={14} aria-hidden /> {ADD[type] ?? t('Add set')}
          </button>
        ))}
        <span className="ml-auto">{after}</span>
      </div>
    </div>
  );
}
