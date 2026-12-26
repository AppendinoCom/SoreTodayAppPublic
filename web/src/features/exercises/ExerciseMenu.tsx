import { Archive, Check, EyeOff, Library, Unlink, Video } from 'lucide-react';
import { useId, useState, type FormEvent } from 'react';
import type { CatalogExercise } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { webLink } from '../../lib/webLink';
import {
  EXERCISE_MARKS,
  NO_MARK,
  useExerciseMarks,
  type ExerciseMark,
} from '../../prefs/exerciseMarks';
import { useMove } from '../../catalog/moves/useMove';
import { TextField } from '../../ui/Fields';
import { Menu, type MenuItem } from '../../ui/Menu';
import { Modal } from '../../ui/Overlay';
import { ArchiveDialog } from './OwnExerciseActions';
import { useExerciseWrites } from '../../catalog/useExercise';
import { t } from '../../text/text';

type Asked = 'video' | 'twin' | 'archive';

/** Kept for one the lifter said is no exercise of the library, so nothing pairs it by its name. */
const UNPAIRED = '-';

/** What an exercise not of the library can be told about its twin there. */
function twinItems(
  exercise: CatalogExercise,
  isDrawn: boolean,
  ask: (what: Asked) => void,
  unpair: () => void,
): MenuItem[] {
  if (exercise.source === 'library') return [];
  const { library_id: twin } = exercise;
  const isPaired = twin !== null && twin !== UNPAIRED;
  return [
    {
      label: isPaired ? t('Choose another library exercise') : t('Link to library exercise'),
      icon: <Library size={15} aria-hidden />,
      onSelect: () => ask('twin'),
    },
    // A picture found by the name alone is taken away the same way as a pairing.
    ...(isPaired || isDrawn
      ? [
          {
            label: isPaired ? t('Unlink from the library') : t('Show no picture'),
            icon: isPaired ? <Unlink size={15} aria-hidden /> : <EyeOff size={15} aria-hidden />,
            onSelect: unpair,
          },
        ]
      : []),
  ];
}

const markItems = (
  current: ExerciseMark | null,
  setMark: (mark: ExerciseMark | null) => void,
): MenuItem[] =>
  [...EXERCISE_MARKS, { mark: null, label: NO_MARK }].map(({ mark, label }, index) => ({
    label,
    icon: <Check size={15} aria-hidden className={mark === current ? '' : 'invisible'} />,
    onSelect: () => setMark(mark),
    heading: index === 0 ? t('In the Smart workout') : undefined,
  }));

/** What any exercise takes: a video, a library twin, how often it is offered; an own one goes. */
export function ExerciseMenu({ exercise }: { exercise: CatalogExercise }) {
  const [asked, setAsked] = useState<Asked | null>(null);
  const { marks, setMark } = useExerciseMarks();
  const { video, twin } = useExerciseWrites(exercise.id);
  // A coach reads the client's settings and does not change them.
  const isOwn = useAuth().activeClient === null;
  const isDrawn = Boolean(useMove(exercise));
  const close = () => setAsked(null);
  const items: MenuItem[] = [
    {
      label: exercise.video_url === null ? t('Add video link') : t('Video link'),
      icon: <Video size={15} aria-hidden />,
      onSelect: () => setAsked('video'),
    },
    ...twinItems(exercise, isDrawn, setAsked, () => twin.mutate(null)),
    ...(isOwn
      ? markItems(marks.get(exercise.id) ?? null, (mark) => void setMark(exercise.id, mark))
      : []),
    ...(exercise.source === 'own'
      ? [
          {
            label: t('Archive'),
            icon: <Archive size={15} aria-hidden />,
            onSelect: () => setAsked('archive'),
            ruled: true,
          },
        ]
      : []),
  ];
  return (
    <>
      <Menu label={t('More actions for the exercise')} items={items} />
      {asked === 'video' && (
        <VideoLinkDialog
          link={exercise.video_url}
          isBusy={video.isPending}
          onSave={(link) => video.mutate(link, { onSuccess: close })}
          onClose={close}
        />
      )}
      <ExercisePicker
        open={asked === 'twin'}
        title={t('Which library exercise is it?')}
        initialMuscles={exercise.primary_muscles}
        isLibraryOnly
        onPick={({ id }) => {
          close();
          twin.mutate(id);
        }}
        onClose={close}
      />
      {asked === 'archive' && <ArchiveDialog exercise={exercise} onClose={close} />}
    </>
  );
}

function VideoLinkDialog({
  link,
  isBusy,
  onSave,
  onClose,
}: {
  link: string | null;
  isBusy: boolean;
  onSave: (link: string | null) => void;
  onClose: () => void;
}) {
  const formId = useId();
  const [text, setText] = useState(link ?? '');
  const [isWrong, setWrong] = useState(false);
  const save = (event: FormEvent) => {
    event.preventDefault();
    const typed = webLink(text);
    if (typed === null) setWrong(true);
    else onSave(typed);
  };
  const footer = (
    <>
      {link !== null && <RemoveLink isBusy={isBusy} onRemove={() => onSave(null)} />}
      <button type="button" className="btn btn-secondary" onClick={onClose}>
        {t('Cancel')}
      </button>
      <button type="submit" form={formId} className="btn btn-primary" disabled={isBusy}>
        {t('Save')}
      </button>
    </>
  );
  return (
    <Modal
      open
      title={t('Video link')}
      subtitle={t('Paste a YouTube link and the exercise gets its preview.')}
      onClose={onClose}
      footer={footer}
    >
      <form id={formId} onSubmit={save}>
        <LinkField
          text={text}
          isWrong={isWrong}
          onChange={(next) => {
            setText(next);
            setWrong(false);
          }}
        />
      </form>
    </Modal>
  );
}

const RemoveLink = ({ isBusy, onRemove }: { isBusy: boolean; onRemove: () => void }) => (
  <button
    type="button"
    className="btn btn-ghost mr-auto text-rd"
    disabled={isBusy}
    onClick={onRemove}
  >
    {t('Remove link')}
  </button>
);

const LinkField = ({
  text,
  isWrong,
  onChange,
}: {
  text: string;
  isWrong: boolean;
  onChange: (text: string) => void;
}) => (
  <TextField
    label={t('Link')}
    inputMode="url"
    autoFocus
    autoComplete="off"
    maxLength={2000}
    placeholder="youtube.com/watch?v=…"
    value={text}
    aria-invalid={isWrong}
    hint={isWrong ? t('This does not look like a link') : undefined}
    onChange={(event) => onChange(event.target.value)}
  />
);
