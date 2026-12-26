import { describe, expect, it } from 'vitest';
import { isYoutubeVideo, webLink } from './webLink';

describe('a typed link', () => {
  it('gets a scheme when it has none', () => {
    expect(webLink(' youtu.be/dQw4w9WgXcQ ')).toBe('https://youtu.be/dQw4w9WgXcQ');
    expect(webLink('http://example.com/a?b=c')).toBe('http://example.com/a?b=c');
  });

  it('is none without a site', () => {
    for (const typed of ['', '  ', 'hello', 'mailto:a@b.cz', 'javascript:alert(1)', 'https://'])
      expect(webLink(typed), typed).toBeNull();
  });
});

describe('a YouTube video', () => {
  it('is known by any of its links', () => {
    for (const link of [
      'https://www.youtube.com/watch?v=dQw4w9WgXcQ&t=4',
      'youtu.be/dQw4w9WgXcQ?si=x',
      'https://youtube.com/shorts/dQw4w9WgXcQ',
      'https://m.youtube.com/live/dQw4w9WgXcQ',
    ])
      expect(isYoutubeVideo(link), link).toBe(true);
  });

  it('is not a channel or another site', () => {
    for (const link of ['https://youtube.com/@name', 'https://vimeo.com/123', 'youtu.be/short'])
      expect(isYoutubeVideo(link), link).toBe(false);
  });
});
