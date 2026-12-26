import { describe, expect, it } from 'vitest';
import { editorKeyOf } from './useEditorKeys';

const press = (key: string, held: Partial<Record<'metaKey' | 'ctrlKey' | 'shiftKey', true>>) => ({
  key,
  metaKey: false,
  ctrlKey: false,
  shiftKey: false,
  altKey: false,
  ...held,
});

describe('the keys of the editor', () => {
  it('save, take back and do again on a Mac and elsewhere', () => {
    expect(editorKeyOf(press('s', { metaKey: true }), false)).toBe('save');
    expect(editorKeyOf(press('S', { ctrlKey: true }), false)).toBe('save');
    expect(editorKeyOf(press('z', { metaKey: true }), false)).toBe('undo');
    expect(editorKeyOf(press('Z', { metaKey: true, shiftKey: true }), false)).toBe('redo');
    expect(editorKeyOf(press('y', { ctrlKey: true }), false)).toBe('redo');
  });

  it('leave undo to a field with letters not committed yet, never save', () => {
    expect(editorKeyOf(press('z', { metaKey: true }), true)).toBeNull();
    expect(editorKeyOf(press('s', { metaKey: true }), true)).toBe('save');
  });

  it('leave plain letters alone', () => {
    expect(editorKeyOf(press('s', {}), false)).toBeNull();
  });
});
