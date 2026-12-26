import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { ExerciseImage, ExerciseThumb, isMissingStill } from './ExercisePicture';
import { testExercise } from './testExercise';

const filmed = testExercise({
  id: 'own.1',
  name: 'Mine',
  thumbnail_url: 'https://video.example/still.jpg',
  video_url: 'https://video.example/watch',
});

/** Until the movements are loaded, and for an exercise that is not drawn. */
describe('the picture of an exercise without its movement', () => {
  it('is the still of its video loaded only in view, a grey tile without one', () => {
    expect(renderToStaticMarkup(<ExerciseThumb exercise={filmed} />)).toContain('loading="lazy"');
    const none = renderToStaticMarkup(<ExerciseThumb exercise={testExercise()} />);
    expect(none).not.toContain('<img');
    expect(renderToStaticMarkup(<ExerciseThumb exercise={undefined} />)).not.toContain('<img');
  });

  it('of a video that is gone counts as none', () => {
    expect(isMissingStill('https://img.youtube.com/vi/x/mqdefault.jpg', 120)).toBe(true);
    expect(isMissingStill('https://img.youtube.com/vi/x/mqdefault.jpg', 320)).toBe(false);
    expect(isMissingStill('https://media.example/s.jpg', 100)).toBe(false);
  });

  it('opens the video from the big one', () => {
    const html = renderToStaticMarkup(<ExerciseImage exercise={filmed} />);
    expect(html).toContain('href="https://video.example/watch"');
    expect(renderToStaticMarkup(<ExerciseImage exercise={testExercise()} />)).toBe('');
  });
});
