import { Copy, Download } from 'lucide-react';
import { useEffect, useMemo, useRef, useState, type RefObject } from 'react';
import type { RecordKind, Workout, WorkoutSummary } from '../../../api/types';
import { useTheme } from '../../../app/ThemeProvider';
import { useExerciseCatalog } from '../../../catalog/useExerciseCatalog';
import { useWorkoutTitles } from '../../../history/useWorkoutTitles';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { useNotice } from '../../../ui/Notice';
import { Modal } from '../../../ui/Overlay';
import { Segmented } from '../../../ui/Segmented';
import { useBodyWeights } from '../../../wellness/useWellness';
import { drawShareCard, loadShareFont, type SharedWorkout } from './drawShareCard';
import { buildShareCard, type ShareFormat, type ShareOptions } from './shareCard';
import type { ShareTheme } from './shareColors';
import { shareFileName } from './shareText';
import { t, tc } from '../../../text/text';

interface ShareDialogProps {
  workout: Workout;
  records: WorkoutSummary['records'];
  onClose: () => void;
}

const OPEN: ShareOptions = { format: 'square', hideWeights: false, hideBodyWeight: false };

function kindsByExercise(records: WorkoutSummary['records']): Map<string, RecordKind[]> {
  const kinds = new Map<string, RecordKind[]>();
  for (const { exercise_id: id, kind } of records) kinds.set(id, [...(kinds.get(id) ?? []), kind]);
  return kinds;
}

/** What the image shows, by what the lifter chose to show. */
function useShared({ workout, records }: ShareDialogProps, options: ShareOptions) {
  const { nameOf, byId } = useExerciseCatalog();
  const { title } = useWorkoutTitles([workout]);
  const { weightUnit, distanceUnit } = usePreferences().prefs;
  const bodyWeight = useBodyWeights(1).data?.weigh_ins[0]?.kilograms ?? null;
  const named = title(workout);
  const shared = useMemo((): SharedWorkout => {
    const source = {
      exercises: workout.exercises,
      records: kindsByExercise(records),
      distanceIds: new Set(
        workout.exercises
          .map((exercise) => exercise.exercise_id)
          .filter((id) => byId.get(id)?.input_mode === 'distance'),
      ),
      bodyWeight,
    };
    return {
      ...{ card: buildShareCard(source, options), title: named, startedAt: workout.started_at },
      ...{ seconds: workout.totals.duration_seconds, nameOf },
      units: { weight: weightUnit, distance: distanceUnit },
    };
  }, [workout, records, options, byId, nameOf, named, bodyWeight, weightUnit, distanceUnit]);
  return { shared, hasBodyWeight: bodyWeight !== null };
}

const pngOf = (canvas: HTMLCanvasElement): Promise<Blob> =>
  new Promise((resolve, reject) =>
    canvas.toBlob(
      (blob) => (blob ? resolve(blob) : reject(new Error(t('Could not make the image')))),
      'image/png',
    ),
  );

function download(png: Blob, name: string): void {
  const url = URL.createObjectURL(png);
  const link = document.createElement('a');
  link.href = url;
  link.download = name;
  link.click();
  URL.revokeObjectURL(url);
}

const canCopy = typeof ClipboardItem !== 'undefined' && 'clipboard' in navigator;

function Hide({
  label,
  checked,
  disabled = false,
  onChange,
}: {
  label: string;
  checked: boolean;
  disabled?: boolean;
  onChange: (checked: boolean) => void;
}) {
  return (
    <label className="flex items-center gap-2.5 text-sm">
      <input
        type="checkbox"
        className="h-4 w-4 accent-[var(--ac)]"
        checked={checked}
        disabled={disabled}
        onChange={(event) => onChange(event.target.checked)}
      />
      {label}
    </label>
  );
}

/** The canvas of the image, drawn again with every choice. */
function useDrawn(shared: SharedWorkout, format: ShareFormat, theme: ShareTheme) {
  const canvas = useRef<HTMLCanvasElement>(null);
  const [ready, setReady] = useState(false);
  useEffect(() => {
    let isCurrent = true;
    void loadShareFont().finally(() => {
      if (!isCurrent || !canvas.current) return;
      drawShareCard(canvas.current, shared, { format, theme });
      setReady(true);
    });
    return () => {
      isCurrent = false;
    };
  }, [shared, format, theme]);
  return { canvas, ready };
}

interface ChoicesProps {
  options: ShareOptions;
  onChange: (some: Partial<ShareOptions>) => void;
  theme: ShareTheme;
  onTheme: (theme: ShareTheme) => void;
  hasBodyWeight: boolean;
}

/** The shape and the look of the image, and what it leaves out. */
function Choices({ options, onChange, theme, onTheme, hasBodyWeight }: ChoicesProps) {
  return (
    <>
      <div className="flex flex-wrap gap-x-8 gap-y-3 max-lg:flex-col">
        <Segmented
          options={[
            { value: 'square', label: t('Square') },
            { value: 'story', label: t('Story') },
          ]}
          value={options.format}
          onChange={(format) => onChange({ format })}
        />
        <Segmented
          options={[
            { value: 'light', label: tc('theme', 'Light') },
            { value: 'dark', label: tc('theme', 'Dark') },
          ]}
          value={theme}
          onChange={onTheme}
        />
      </div>
      <div className="flex flex-wrap gap-x-8 gap-y-2.5">
        <Hide
          label={t('Hide weights')}
          checked={options.hideWeights}
          onChange={(hideWeights) => onChange({ hideWeights })}
        />
        {hasBodyWeight && (
          <Hide
            label={t('Hide body weight')}
            checked={options.hideWeights || options.hideBodyWeight}
            disabled={options.hideWeights}
            onChange={(hideBodyWeight) => onChange({ hideBodyWeight })}
          />
        )}
      </div>
    </>
  );
}

/** Taking the drawn image away: as a file, or to the clipboard. */
function useTaken(canvas: RefObject<HTMLCanvasElement | null>, fileName: string) {
  const notice = useNotice();
  const take = (work: (canvas: HTMLCanvasElement) => Promise<void>) => () => {
    if (canvas.current) work(canvas.current).catch((error: unknown) => notice.error(error));
  };
  return {
    copy: take(async (drawn) => {
      // Handed over as a promise: Safari allows the clipboard only within the click itself.
      await navigator.clipboard.write([new ClipboardItem({ 'image/png': pngOf(drawn) })]);
      notice.show(t('Image copied'));
    }),
    save: take(async (drawn) => download(await pngOf(drawn), fileName)),
  };
}

/** A finished workout as an image: how it looks, what it hides, and taking it away. */
export function ShareDialog(props: ShareDialogProps) {
  const { workout, onClose } = props;
  const [options, setOptions] = useState(OPEN);
  const [theme, setTheme] = useState<ShareTheme>(useTheme().theme);
  const { shared, hasBodyWeight } = useShared(props, options);
  const { canvas, ready } = useDrawn(shared, options.format, theme);
  const { copy, save } = useTaken(canvas, shareFileName(workout.started_at, options.format));
  return (
    <Modal
      open
      title={t('Share workout')}
      onClose={onClose}
      footer={
        <>
          {canCopy && (
            <button type="button" className="btn btn-secondary" disabled={!ready} onClick={copy}>
              <Copy size={15} aria-hidden /> {t('Copy image')}
            </button>
          )}
          <button type="button" className="btn btn-primary" disabled={!ready} onClick={save}>
            <Download size={15} aria-hidden /> {t('Download PNG')}
          </button>
        </>
      }
    >
      <div className="space-y-4">
        <div className="grid h-[min(46vh,400px)] place-items-center">
          <canvas
            ref={canvas}
            role="img"
            aria-label={t('Workout image')}
            className="max-h-[min(46vh,400px)] max-w-full border border-line"
          />
        </div>
        <Choices
          {...{ options, theme, hasBodyWeight }}
          onChange={(some) => setOptions((now) => ({ ...now, ...some }))}
          onTheme={setTheme}
        />
      </div>
    </Modal>
  );
}
