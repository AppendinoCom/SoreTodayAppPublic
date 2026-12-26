import { useMemo } from 'react';
import { qrOf } from '../lib/qr';

/** The light border a code needs around it, in modules. */
const QUIET = 4;

/** A text as a QR code, dark on white in both themes: what phone cameras read best. */
export function QrCode({ text, label }: { text: string; label: string }) {
  const grid = useMemo(() => qrOf(text), [text]);
  if (grid === null) return null;
  const side = grid.length + 2 * QUIET;
  const path = grid
    .flatMap((row, y) =>
      row.map((isDark, x) => (isDark ? `M${x + QUIET} ${y + QUIET}h1v1h-1z` : '')),
    )
    .join('');
  return (
    <svg
      role="img"
      aria-label={label}
      viewBox={`0 0 ${side} ${side}`}
      shapeRendering="crispEdges"
      className="h-44 w-44 shrink-0 rounded-lg bg-white"
    >
      <path d={path} fill="#111111" />
    </svg>
  );
}
