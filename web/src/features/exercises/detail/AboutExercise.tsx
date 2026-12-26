import { ExternalLink, Play } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { CatalogExercise } from '../../../api/types';
import { ExerciseImage, ExerciseThumb, useHasMovement } from '../../../catalog/ExercisePicture';
import { useMove } from '../../../catalog/moves/useMove';
import { equipmentWord } from '../../../catalog/shownWords';
import { useExerciseCatalog } from '../../../catalog/useExerciseCatalog';
import { isYoutubeVideo } from '../../../lib/webLink';
import { markLabel, useExerciseMarks } from '../../../prefs/exerciseMarks';
import { exercisePath } from '../../../stats/opens';
import { usePeriod } from '../../../stats/useStats';
import { cn } from '../../../ui/cn';
import { Section } from '../../../ui/Section';
import { useExercise, useStepsInLanguage } from '../../../catalog/useExercise';
import { libraryNumber, shownSteps } from '../../../catalog/shownExercises';
import { planText } from '../../../text/planTexts';
import { t } from '../../../text/text';

const LIBRARY = 'lib.';

/** The picture and what the exercise is: its video, equipment, how to do it, alternatives. */
export function AboutExercise({
  id,
  known,
  startsOpen,
  isWide,
}: {
  id: string;
  known: CatalogExercise | undefined;
  startsOpen: boolean;
  /** Has the width of the page: the words stand beside the picture. */
  isWide: boolean;
}) {
  const full = useExercise(id).data;
  const steps = useStepsInLanguage(libraryNumber(id, full?.library_id));
  const isPictured = useHasMovement(known);
  return (
    <Section title={t('About')}>
      <div
        className={cn(
          'space-y-3 pt-3',
          isWide &&
            isPictured &&
            'sm:grid sm:grid-cols-[15rem_minmax(0,1fr)] sm:gap-8 sm:space-y-0',
        )}
      >
        {isPictured && (
          <div className="max-w-sm space-y-3">
            <ExerciseImage exercise={known} />
            <Video exercise={known} />
          </div>
        )}
        <div className="min-w-0 space-y-4">
          <Facts id={id} known={known} />
          {full?.note && <ProgramNote text={planText(full.note)} />}
          {full && <Steps steps={shownSteps(full.instructions, steps)} startsOpen={startsOpen} />}
          {full && <Alternatives ids={full.substitution_ids} />}
        </div>
      </div>
    </Section>
  );
}

/** The link to the video, where the picture above is not its still already. */
function Video({ exercise }: { exercise: CatalogExercise | undefined }) {
  const isDrawn = Boolean(useMove(exercise));
  const url = exercise?.video_url ?? null;
  if (url === null) return null;
  const isYoutube = isYoutubeVideo(url);
  if (isYoutube && !isDrawn) return null;
  const Icon = isYoutube ? Play : ExternalLink;
  return (
    <a className="btn btn-secondary" href={url} target="_blank" rel="noreferrer noopener">
      <Icon size={15} aria-hidden /> {isYoutube ? t('Watch video') : t('Open video')}
    </a>
  );
}

function Facts({ id, known }: { id: string; known: CatalogExercise | undefined }) {
  const { link } = usePeriod();
  const { byId } = useExerciseCatalog();
  const mark = useExerciseMarks().marks.get(id);
  const twin = known?.source === 'library' ? undefined : byId.get(`${LIBRARY}${known?.library_id}`);
  const equipment = (known?.equipment ?? []).map(equipmentWord).join(', ');
  if (!equipment && !twin && mark === undefined) return null;
  return (
    <dl className="space-y-1 text-[13px]">
      {equipment && <Fact label={t('Equipment')}>{equipment}</Fact>}
      {twin && (
        <Fact label={t('Library exercise')}>
          <Link to={link(exercisePath(twin.id))} className="link">
            {twin.name}
          </Link>
        </Fact>
      )}
      {mark !== undefined && <Fact label={t('Smart workout')}>{markLabel(mark)}</Fact>}
    </dl>
  );
}

function Fact({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="grid grid-cols-[6.5rem_minmax(0,1fr)] gap-3">
      <dt className="text-mu">{label}</dt>
      <dd>{children}</dd>
    </div>
  );
}

const Heading = ({ children }: { children: ReactNode }) => (
  <h3 className="border-b border-line pb-1.5 text-[13px] text-mu">{children}</h3>
);

/** What the program the exercise came with says about it. */
function ProgramNote({ text }: { text: string }) {
  return (
    <div>
      <Heading>{t('From the program')}</Heading>
      <p className="whitespace-pre-line pt-2 text-sm">{text}</p>
    </div>
  );
}

const SHOWN_CLOSED = 2;

/** How to do it, step by step; one the lifter knows shows the first steps (the app's rule). */
function Steps({ steps, startsOpen }: { steps: readonly string[]; startsOpen: boolean }) {
  const [isOpen, setOpen] = useState(startsOpen);
  if (steps.length === 0) return null;
  const canClose = steps.length > SHOWN_CLOSED + 1;
  return (
    <div>
      <Heading>{t('How to do it')}</Heading>
      <ol className="list-decimal space-y-1.5 pl-5 pt-2 text-sm marker:text-mu">
        {steps.slice(0, isOpen || !canClose ? undefined : SHOWN_CLOSED).map((step, index) => (
          <li key={index}>{step}</li>
        ))}
      </ol>
      {canClose && (
        <button
          type="button"
          className="link mt-2 text-[13px]"
          onClick={() => setOpen((old) => !old)}
        >
          {isOpen
            ? t('Show fewer steps')
            : t('{count, plural, one{Show all {count} step} other{Show all {count} steps}}', {
                count: steps.length,
              })}
        </button>
      )}
    </div>
  );
}

function Alternatives({ ids }: { ids: readonly string[] }) {
  const { link } = usePeriod();
  const { byId } = useExerciseCatalog();
  const known = ids.flatMap((id) => byId.get(id) ?? []);
  if (known.length === 0) return null;
  return (
    <div>
      <Heading>{t('Alternatives')}</Heading>
      <ul>
        {known.map((exercise) => (
          <li key={exercise.id} className="border-b border-line">
            <Link
              to={link(exercisePath(exercise.id))}
              className="flex items-center gap-2.5 py-1.5 text-sm hover:bg-hover"
            >
              <ExerciseThumb exercise={exercise} />
              <span className="truncate">{exercise.name}</span>
            </Link>
          </li>
        ))}
      </ul>
    </div>
  );
}
