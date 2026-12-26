/** How a column name is compared: lower case, words only. */
export const columnKey = (name: string): string =>
  name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .trim();

/** A file with more rows than the server reads at once. */
export class CsvTooLongError extends Error {
  constructor(readonly maxRows: number) {
    super(`The file has more than ${maxRows} rows`);
    this.name = 'CsvTooLongError';
  }
}

/**
 * A CSV file read into a header and rows of cells (`app/lib/domain/import/csv_table.dart`).
 *
 * Reads what spreadsheet apps write: quoted cells with commas, line breaks and doubled quotes
 * inside, a byte order mark, CRLF line ends, and a semicolon instead of a comma where the first
 * line uses one. Lines with nothing in them are left out.
 */
export class CsvTable {
  private readonly columns: ReadonlyMap<string, number>;
  /** The place of a column by the name it is asked for, so a name is compared once. */
  private readonly asked = new Map<string, number | undefined>();

  private constructor(
    /** The column names as the file writes them. */
    readonly header: readonly string[],
    readonly rows: readonly (readonly string[])[],
  ) {
    this.columns = new Map(header.map((name, index) => [columnKey(name), index]));
  }

  static parse(text: string, maxRows = Infinity): CsvTable {
    const source = text.startsWith('\uFEFF') ? text.slice(1) : text;
    const [header, ...rows] = recordsOf(source, delimiterOf(source), maxRows);
    return new CsvTable(header?.map((name) => name.trim()) ?? [], rows);
  }

  private placeOf(name: string): number | undefined {
    if (!this.asked.has(name)) this.asked.set(name, this.columns.get(columnKey(name)));
    return this.asked.get(name);
  }

  /** `Exercise Name`, `exercise_name` and `EXERCISE NAME` are one column. */
  has(name: string): boolean {
    return this.placeOf(name) !== undefined;
  }

  /** The first of `names` the file has. */
  firstOf(names: readonly string[]): string | undefined {
    return names.find((name) => this.has(name));
  }

  /** The trimmed text of a column in `row`; empty when the file or the row does not have it. */
  cell(row: readonly string[], name: string): string {
    const index = this.placeOf(name);
    return index === undefined ? '' : (row[index]?.trim() ?? '');
  }

  /**
   * The text of a column in a file that writes text without quotes: its commas cut it into more
   * cells than the header has, and those are put together again.
   */
  unquotedCell(row: readonly string[], name: string): string {
    const index = this.placeOf(name);
    if (index === undefined) return '';
    const extra = Math.max(0, row.length - this.header.length);
    return row
      .slice(index, index + 1 + extra)
      .join(',')
      .trim();
  }
}

/** A semicolon when the first line with either has more of them than commas outside quotes. */
function delimiterOf(text: string): string {
  let commas = 0;
  let semicolons = 0;
  let quoted = false;
  for (const char of text) {
    if (char === '"') quoted = !quoted;
    else if (quoted) continue;
    else if (char === ',') commas += 1;
    else if (char === ';') semicolons += 1;
    else if ((char === '\n' || char === '\r') && commas + semicolons > 0) break;
  }
  return semicolons > commas ? ';' : ',';
}

/** Puts records together from the pieces between quotes, delimiters and line ends. */
class RecordReader {
  readonly records: string[][] = [];
  private record: string[] = [];
  private field = '';

  /** `maxRows` rows under a header. */
  constructor(private readonly maxRows: number) {}

  add(piece: string): void {
    if (piece !== '') this.field += piece;
  }

  endField(): void {
    this.record.push(this.field);
    this.field = '';
  }

  endRecord(): void {
    this.endField();
    if (this.record.some((cell) => cell.trim() !== '')) this.records.push(this.record);
    this.record = [];
    if (this.records.length > this.maxRows + 1) throw new CsvTooLongError(this.maxRows);
  }
}

function recordsOf(text: string, delimiter: string, maxRows: number): string[][] {
  const reader = new RecordReader(maxRows);
  const stop = delimiter === ';' ? /[";\r\n]/g : /[",\r\n]/g;
  let at = 0;
  while (at < text.length) {
    stop.lastIndex = at;
    const end = stop.exec(text)?.index ?? text.length;
    reader.add(text.slice(at, end));
    const char = text[end];
    at = end + 1;
    if (char === '"') at = quotedFrom(text, at, reader);
    else if (char === delimiter) reader.endField();
    else if (char !== undefined) {
      if (char === '\r' && text[at] === '\n') at += 1;
      reader.endRecord();
    }
  }
  reader.endRecord();
  return reader.records;
}

/** Reads a quoted part from just after its quote; where the reading goes on after it. */
function quotedFrom(text: string, start: number, reader: RecordReader): number {
  let at = start;
  for (;;) {
    const quote = text.indexOf('"', at);
    if (quote < 0) {
      reader.add(text.slice(at));
      return text.length;
    }
    reader.add(text.slice(at, quote));
    if (text[quote + 1] !== '"') return quote + 1;
    reader.add('"');
    at = quote + 2;
  }
}
