import { describe, expect, it } from 'vitest';
import { videoStillOf, youtubeVideoId } from './video-still.js';

it('the still of an exercise is that of its YouTube video', () => {
  expect(videoStillOf('youtu.be/y28L1m1PYUQ')).toBe(
    'https://img.youtube.com/vi/y28L1m1PYUQ/mqdefault.jpg',
  );
  expect(videoStillOf('https://vimeo.com/123')).toBeNull();
  expect(videoStillOf(null)).toBeNull();
});

describe('the video of a YouTube link', () => {
  it.each([
    ['https://www.youtube.com/watch?v=y28L1m1PYUQ&t=3', 'y28L1m1PYUQ'],
    ['youtu.be/y28L1m1PYUQ', 'y28L1m1PYUQ'],
    ['https://m.youtube.com/shorts/y28L1m1PYUQ', 'y28L1m1PYUQ'],
    ['https://www.youtube-nocookie.com/embed/y28L1m1PYUQ', 'y28L1m1PYUQ'],
    ['https://vimeo.com/123', null],
    ['mailto:a@youtube.com', null],
    ['hello', null],
    ['', null],
    [null, null],
  ])('%s is %s', (link, id) => {
    expect(youtubeVideoId(link)).toBe(id);
  });
});
