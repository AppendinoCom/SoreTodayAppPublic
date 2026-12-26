import { useMemo } from 'react';
import { qrPath } from './qr';

/**
 * The QR code of a link. Always dark on white, in both themes: phone cameras read a light
 * code on dark poorly, and the white square is what people know to point at.
 */
export function QrCode({
  value,
  size = 176,
  label,
}: {
  value: string;
  size?: number;
  label: string;
}) {
  const { size: modules, path } = useMemo(() => qrPath(value), [value]);
  return (
    <svg
      role="img"
      aria-label={label}
      width={size}
      height={size}
      viewBox={`0 0 ${modules} ${modules}`}
      shapeRendering="crispEdges"
      className="rounded-[14px]"
    >
      <rect width={modules} height={modules} fill="#ffffff" />
      <path d={path} fill="#111111" />
    </svg>
  );
}
