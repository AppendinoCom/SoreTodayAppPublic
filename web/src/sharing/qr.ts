import qrcode from 'qrcode-generator';

/** A QR code as an SVG path of its dark modules, one unit per module, with a quiet zone of 4. */
export interface QrPath {
  size: number;
  path: string;
}

/** Encodes `text` (a link) at error correction M, the smallest version that fits. */
export function qrPath(text: string): QrPath {
  const code = qrcode(0, 'M');
  code.addData(text, 'Byte');
  code.make();
  const count = code.getModuleCount();
  const quiet = 4;
  const parts: string[] = [];
  for (let row = 0; row < count; row += 1) {
    for (let col = 0; col < count; col += 1) {
      if (code.isDark(row, col)) parts.push(`M${col + quiet} ${row + quiet}h1v1h-1z`);
    }
  }
  return { size: count + quiet * 2, path: parts.join('') };
}
