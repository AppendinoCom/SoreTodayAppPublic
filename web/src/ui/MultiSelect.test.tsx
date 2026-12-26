import { renderToStaticMarkup } from 'react-dom/server';
import { expect, it } from 'vitest';
import { MultiSelect } from './MultiSelect';

const field = (value: string[]) =>
  renderToStaticMarkup(
    <MultiSelect
      label="Muscles"
      all="All muscles"
      text={value.join(', ')}
      groups={() => {
        throw new Error('counted while closed');
      }}
      value={value}
      onChange={() => undefined}
    />,
  );

it('says what is picked, or all, and counts nothing until it is opened', () => {
  expect(field([])).toContain('aria-label="Muscles: All muscles"');
  expect(field(['Chest', 'Lats'])).toContain('aria-label="Muscles: Chest, Lats"');
  expect(field([])).toContain('aria-expanded="false"');
});
