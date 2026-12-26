/**
 * How this app writes a CSV file (the app's `csv_format.dart`): RFC 4180 with CRLF line ends, a
 * byte order mark so spreadsheets read accents right, and a `.` before decimals.
 */

export const CSV_BYTE_ORDER_MARK = '\uFEFF';
const LINE_END = '\r\n';

/** One CSV field: quoted when it holds a comma, a quote, a line break or a space at either end. */
function csvField(value: string): string {
  const isSpaced = value.startsWith(' ') || value.endsWith(' ');
  if (!isSpaced && !/[",\r\n]/.test(value)) return value;
  return `"${value.replaceAll('"', '""')}"`;
}

/** One record with its line end. */
export const csvRecord = (fields: readonly string[]): string =>
  fields.map(csvField).join(',') + LINE_END;

/** At most `decimals` decimals and no trailing zeros; empty for null. */
export function csvNumber(value: number | null | undefined, decimals = 3): string {
  if (value === null || value === undefined || !Number.isFinite(value)) return '';
  if (Number.isInteger(value)) return String(value === 0 ? 0 : value);
  const text = value.toFixed(decimals).replace(/\.?0+$/, '');
  return text === '-0' ? '0' : text;
}
