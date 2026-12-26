import { Dumbbell, Play } from 'lucide-react';
import { useState } from 'react';
import type { CatalogExercise } from '../api/types';
import { cn } from '../ui/cn';
import type { Drawable } from './moves/motion';
import { useMove } from './moves/useMove';
import { t } from '../text/text';

/**
 * For a video that is gone YouTube sends a grey picture of its own, 120 px wide, in place of an
 * error; the stills asked for are wider.
 */
export const isMissingStill = (url: string, width: number): boolean =>
  /(^|\.)(youtube|ytimg)\.com$/.test(new URL(url).hostname) && width <= 120;

function NeutralTile({ size }: { size: number }) {
  return (
    <span className="grid h-full w-full place-items-center bg-hover text-li">
      <Dumbbell size={size} aria-hidden />
    </span>
  );
}

/**
 * The small picture of an exercise in a row: a moment of its movement, or the still of its video
 * where there is none. Drawn or loaded only when it comes into view; a grey tile stands there
 * until then, and where there is none or it does not load.
 */
export function ExerciseThumb({
  exercise,
  className = 'h-9 w-9',
}: {
  exercise: Drawable | undefined;
  className?: string;
}) {
  const move = useMove(exercise);
  return (
    <span
      className={cn(
        'relative block shrink-0 overflow-hidden rounded-control border border-line',
        className,
      )}
    >
      {move ? move.still : <SmallStill url={(move === null && exercise?.thumbnail_url) || null} />}
    </span>
  );
}

function SmallStill({ url }: { url: string | null }) {
  const [loaded, setLoaded] = useState<{ url: string; isShown: boolean } | null>(null);
  const state = loaded?.url === url ? loaded : null;
  return (
    <>
      {!state?.isShown && <NeutralTile size={14} />}
      {url !== null && state?.isShown !== false && (
        <img
          src={url}
          alt=""
          loading="lazy"
          decoding="async"
          referrerPolicy="no-referrer"
          className={cn(
            'absolute inset-0 h-full w-full bg-white object-cover',
            !state && 'opacity-0',
          )}
          onLoad={({ currentTarget: { naturalWidth } }) =>
            setLoaded({ url, isShown: !isMissingStill(url, naturalWidth) })
          }
          onError={() => setLoaded({ url, isShown: false })}
        />
      )}
    </>
  );
}

/** The still of the exercise's video, which opens it. */
function VideoStill({ url, still }: { url: string; still: string }) {
  const [broken, setBroken] = useState(false);
  if (broken) return null;
  return (
    <a
      href={url}
      target="_blank"
      rel="noreferrer noopener"
      aria-label={t('Play the video')}
      className="relative block aspect-video overflow-hidden rounded-control border border-line"
    >
      <img
        src={still}
        alt=""
        decoding="async"
        referrerPolicy="no-referrer"
        className="h-full w-full object-cover"
        onLoad={({ currentTarget: { naturalWidth } }) =>
          isMissingStill(still, naturalWidth) && setBroken(true)
        }
        onError={() => setBroken(true)}
      />
      <span className="absolute inset-0 m-auto grid h-9 w-9 place-items-center rounded-full bg-black/60 text-white">
        <Play size={16} aria-hidden />
      </span>
    </a>
  );
}

/** How the exercise moves; where that is not known, the still of its video. */
export function ExerciseImage({ exercise }: { exercise: CatalogExercise | undefined }) {
  const move = useMove(exercise);
  if (move) return move.moving;
  if (move === undefined) return null;
  const { video_url: video, thumbnail_url: still } = exercise ?? {};
  return video && still ? <VideoStill url={video} still={still} /> : null;
}

/** Whether there is anything to see of how the exercise is done: its movement or its video. */
export const useHasMovement = (exercise: CatalogExercise | undefined): boolean =>
  Boolean(useMove(exercise)) || Boolean(exercise?.video_url);
