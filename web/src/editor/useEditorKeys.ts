import { useEffect, useRef } from 'react';

interface EditorKeys {
  save: () => void;
  undo: () => void;
  redo: () => void;
}

/** Which editor command a key press asks for; null leaves the key to the browser. */
export function editorKeyOf(
  event: Pick<KeyboardEvent, 'key' | 'metaKey' | 'ctrlKey' | 'shiftKey' | 'altKey'>,
  typing: boolean,
): keyof EditorKeys | null {
  if (!(event.metaKey || event.ctrlKey) || event.altKey) return null;
  const key = event.key.toLowerCase();
  if (key === 's' && !event.shiftKey) return 'save';
  // Letters not committed yet are the field's own to take back.
  if (typing) return null;
  if (key === 'z') return event.shiftKey ? 'redo' : 'undo';
  return key === 'y' && event.ctrlKey ? 'redo' : null;
}

/** ⌘S / Ctrl+S saves, ⌘Z takes back and ⇧⌘Z does again, wherever the focus is on the page. */
export function useEditorKeys(keys: EditorKeys): void {
  const latest = useRef(keys);
  latest.current = keys;
  useEffect(() => {
    const listener = (event: KeyboardEvent) => {
      const field = document.activeElement instanceof HTMLElement ? document.activeElement : null;
      const command = editorKeyOf(event, field?.dataset.typing !== undefined);
      if (command === null) return;
      event.preventDefault();
      if (command !== 'save') return latest.current[command]();
      // What is being typed belongs to the save: leaving the field commits it first.
      field?.blur();
      window.setTimeout(() => {
        latest.current.save();
        field?.focus();
      });
    };
    document.addEventListener('keydown', listener);
    return () => document.removeEventListener('keydown', listener);
  }, []);
}
