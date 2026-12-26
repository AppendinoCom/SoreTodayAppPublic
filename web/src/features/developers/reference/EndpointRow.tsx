import { ChevronDown } from 'lucide-react';
import { useState } from 'react';
import { config } from '../../../config';
import { CodeBlock } from '../../../ui/CopyKit';
import { cn } from '../../../ui/cn';
import { curlOf } from '../snippets';
import type { Endpoint, Schemas } from './openapi';
import { exampleOf, fieldRows, typeText, type FieldRow } from './schemaView';
import { t } from '../../../text/text';

/** Words of the document; what stands between backticks there is code. */
function Words({ text }: { text: string }) {
  return text.split('`').map((part, index) =>
    index % 2 === 1 ? (
      <code key={index} className="font-mono text-xs">
        {part}
      </code>
    ) : (
      part
    ),
  );
}

function Fields({ title, rows }: { title: string; rows: readonly FieldRow[] }) {
  if (rows.length === 0) return null;
  return (
    <div>
      <h4 className="label">{title}</h4>
      <ul className="divide-y divide-divider border-y border-divider lg:border-line">
        {rows.map((row) => (
          <li
            key={row.path}
            className="grid gap-x-4 gap-y-0.5 py-2 text-[13px] lg:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]"
          >
            <span className="min-w-0 [overflow-wrap:anywhere]">
              <code className="font-mono text-xs">{row.path}</code>
              {row.isRequired && <span className="ml-2 text-xs text-mu">{t('required')}</span>}
            </span>
            <span className="min-w-0 text-mu [overflow-wrap:anywhere]">
              <code className="font-mono text-xs">{row.type}</code>
              {row.description && (
                <span className="mt-0.5 block">
                  <Words text={row.description} />
                </span>
              )}
            </span>
          </li>
        ))}
      </ul>
    </div>
  );
}

const parameterRows = (endpoint: Endpoint, schemas: Schemas): FieldRow[] =>
  endpoint.parameters.map((parameter) => ({
    path: parameter.in === 'path' ? `{${parameter.name}}` : parameter.name,
    type: typeText(parameter.schema, schemas),
    isRequired: parameter.required === true,
    description: parameter.description ?? parameter.schema.description ?? null,
  }));

function Details({ endpoint, schemas }: { endpoint: Endpoint; schemas: Schemas }) {
  const { answer, body } = endpoint;
  return (
    <div className="space-y-5 pb-6 pt-1 lg:pl-6">
      {endpoint.description && (
        <p className="max-w-3xl text-sm">
          <Words text={endpoint.description} />
        </p>
      )}
      <Fields title={t('Parameters')} rows={parameterRows(endpoint, schemas)} />
      {body && <Fields title={t('Body')} rows={fieldRows(body, schemas)} />}
      <CodeBlock label={t('Request')} code={curlOf(endpoint, config.apiBaseUrl, schemas)} />
      {answer.schema ? (
        <CodeBlock
          label={t('Answer {status}', { status: answer.status })}
          code={JSON.stringify(exampleOf(answer.schema, schemas), null, 2)}
        />
      ) : (
        <p className="text-[13px] text-mu">
          {t('Answers {status} without a body.', { status: answer.status })}
        </p>
      )}
    </div>
  );
}

/** One call of the API: a line of the list which opens in place. */
export function EndpointRow({ endpoint, schemas }: { endpoint: Endpoint; schemas: Schemas }) {
  const [open, setOpen] = useState(false);
  return (
    <li className="border-b border-divider lg:border-line">
      <h3>
        <button
          type="button"
          aria-expanded={open}
          onClick={() => setOpen(!open)}
          className="flex w-full items-start gap-2 rounded-[7px] py-2.5 text-left outline-offset-2 lg:hover:bg-hover"
        >
          <ChevronDown
            size={16}
            className={cn(
              'mt-0.5 shrink-0 text-mu transition-transform duration-150',
              !open && '-rotate-90',
            )}
            aria-hidden
          />
          <span className="grid min-w-0 flex-1 gap-x-4 lg:grid-cols-[minmax(0,2fr)_minmax(0,3fr)]">
            <span className="flex min-w-0 gap-2 font-mono text-xs leading-5">
              <span className="w-12 shrink-0 font-semibold">{endpoint.method}</span>
              <span className="min-w-0 [overflow-wrap:anywhere]">{endpoint.path}</span>
            </span>
            <span className="min-w-0 text-[13px] leading-5 text-mu">
              <Words text={endpoint.summary} />
            </span>
          </span>
        </button>
      </h3>
      {open && <Details endpoint={endpoint} schemas={schemas} />}
    </li>
  );
}
