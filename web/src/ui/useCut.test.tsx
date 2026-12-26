import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { useCut } from './useCut';

function List({ count }: { count: number }) {
  const { rows, more } = useCut(
    Array.from({ length: count }, (_, i) => i + 1),
    3,
  );
  return (
    <>
      <p>{rows.join(' ')}</p>
      {more}
    </>
  );
}

describe('useCut', () => {
  it('shows the first rows and says how many there are', () => {
    const html = renderToStaticMarkup(<List count={5} />);
    expect(html).toContain('<p>1 2 3</p>');
    expect(html).toContain('Show all 5');
  });

  it('adds nothing to a list that fits', () => {
    expect(renderToStaticMarkup(<List count={3} />)).toBe('<p>1 2 3</p>');
  });
});
