import { CirclePause, CirclePlay } from 'lucide-react';
import { useState } from 'react';
import { useReducedMotion } from '../catalog/moves/useReducedMotion';
import { t } from '../text/text';
import type { DatasetPicture } from './datasetIndex';

/** Who the pictures belong to; stands by every one of them. A name, so it is not translated. */
const CREDIT = '© Gym visual';

/** The still of an exercise, for a row of a list. The dataset draws on white. */
export function DatasetStill({ picture }: { picture: DatasetPicture }) {
  const [state, setState] = useState<'loading' | 'shown' | 'broken'>('loading');
  if (state === 'broken') return <span className="block h-full w-full bg-hover" />;
  return (
    <span title={CREDIT} className="absolute inset-0 block bg-white">
      <img
        src={picture.still}
        alt=""
        loading="lazy"
        decoding="async"
        referrerPolicy="no-referrer"
        className="h-full w-full object-contain"
        onLoad={() => setState('shown')}
        onError={() => setState('broken')}
      />
      {state === 'shown' && (
        <svg viewBox="0 0 64 10" aria-hidden className="absolute inset-x-0 bottom-0 w-full">
          <rect width="64" height="10" fill="#fff" opacity="0.8" />
          <text x="32" y="8" textAnchor="middle" fontSize="8" fill="#4b4b4b">
            {CREDIT}
          </text>
        </svg>
      )}
    </span>
  );
}

/**
 * The animation of an exercise. A click stops it and another lets it go on; where the system asks
 * for less motion the still stands there until then.
 */
export function DatasetAnimation({ picture }: { picture: DatasetPicture }) {
  const isCalm = useReducedMotion();
  const [chosen, setChosen] = useState<boolean | null>(null);
  const [isBroken, setBroken] = useState(false);
  const isPlaying = chosen ?? !isCalm;
  if (isBroken) return null;
  const Icon = isPlaying ? CirclePause : CirclePlay;
  return (
    <button
      type="button"
      aria-label={isPlaying ? t('Pause animation') : t('Play animation')}
      className="relative block aspect-[16/10] w-full overflow-hidden rounded-control border border-line bg-white"
      onClick={() => setChosen(!isPlaying)}
    >
      <img
        src={isPlaying ? picture.animation : picture.still}
        alt=""
        decoding="async"
        referrerPolicy="no-referrer"
        className="h-full w-full object-contain"
        onError={() => setBroken(true)}
      />
      <Icon size={18} aria-hidden className="absolute bottom-2 left-2 text-[#4b4b4b]" />
      <span className="absolute bottom-2 right-2 text-[10px] leading-none text-[#4b4b4b]">
        {CREDIT}
      </span>
    </button>
  );
}
