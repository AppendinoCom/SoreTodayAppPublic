import { expect, it } from 'vitest';
import { flipped, themeOf } from './themeMode';

it('looks as the computer does until a look is picked', () => {
  expect(themeOf('system', 'dark')).toBe('dark');
  expect(themeOf('light', 'dark')).toBe('light');
});

it('follows the computer again once the button is back at its look', () => {
  expect(flipped('dark', 'dark')).toBe('light');
  expect(flipped('light', 'dark')).toBe('system');
  expect(flipped('light', 'light')).toBe('dark');
});
