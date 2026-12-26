import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import { DataTable, type Column } from './DataTable';

interface Row {
  id: string;
  name: string;
  sets: number;
}

const columns: Column<Row>[] = [
  { key: 'name', header: 'Workout', cell: (row) => row.name },
  { key: 'sets', header: 'Sets', numeric: true, cell: (row) => row.sets },
];

const render = (rowHref?: (row: Row) => string) =>
  renderToStaticMarkup(
    <MemoryRouter>
      <DataTable
        label="Workouts"
        columns={columns}
        rows={[
          { id: 'a', name: 'Arms & Abs', sets: 13 },
          { id: 'b', name: 'Day 3: Lower Body', sets: 10 },
        ]}
        rowKey={(row) => row.id}
        rowHref={rowHref}
      />
    </MemoryRouter>,
  );

describe('DataTable', () => {
  it('is a labelled table with column headers and numbers on the right', () => {
    const html = render();
    expect(html).toContain('<table');
    expect(html).toContain('aria-label="Workouts"');
    expect(html.match(/<th scope="col"/g)).toHaveLength(2);
    expect(html).toMatch(/<td class="[^"]*text-right tabular-nums[^"]*">13<\/td>/);
    expect(html).not.toContain('<a ');
  });

  it('opens a row through one link in its first cell', () => {
    const html = render((row) => `/progress/history/${row.id}`);
    expect(html.match(/<a /g)).toHaveLength(2);
    expect(html).toContain('href="/progress/history/a"');
  });

  it('opens a row through a pressed button when it selects instead of navigating', () => {
    const html = renderToStaticMarkup(
      <MemoryRouter>
        <DataTable
          label="Days"
          columns={columns}
          rows={[{ id: 'a', name: 'Sat, Dec 19', sets: 1 }]}
          rowKey={(row) => row.id}
          onRowSelect={() => undefined}
          selectedKey="a"
        />
      </MemoryRouter>,
    );
    expect(html).toContain('<button type="button"');
    expect(html).toContain('aria-pressed="true"');
    expect(html).toContain('bg-acl');
  });
});
