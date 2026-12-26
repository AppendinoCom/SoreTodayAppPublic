import { useDeferredValue, useMemo, useState } from 'react';
import { FoldRow } from '../../../ui/FoldRow';
import { ErrorState, PageLoader } from '../../../ui/States';
import { EndpointRow } from './EndpointRow';
import { endpointGroups, searchEndpoints, type EndpointGroup, type Schemas } from './openapi';
import { OPENAPI_URL, useApiDocument } from './useApiDocument';
import { t } from '../../../text/text';

function Group({
  group,
  schemas,
  isSearch,
}: {
  group: EndpointGroup;
  schemas: Schemas;
  /** Found by a search: what matches is shown at once. */
  isSearch: boolean;
}) {
  const [open, setOpen] = useState(false);
  return (
    <FoldRow
      title={group.label}
      aside={group.endpoints.length}
      open={isSearch || open}
      onToggle={() => setOpen(!open)}
    >
      <ul>
        {group.endpoints.map((endpoint) => (
          <EndpointRow key={endpoint.id} endpoint={endpoint} schemas={schemas} />
        ))}
      </ul>
    </FoldRow>
  );
}

/** Every call a key may make, from the document the API generates of itself. */
export function ApiReference() {
  const document = useApiDocument();
  const [text, setText] = useState('');
  const search = useDeferredValue(text);
  const groups = useMemo(
    () => (document.data ? endpointGroups(document.data) : []),
    [document.data],
  );
  const found = useMemo(() => searchEndpoints(groups, search), [groups, search]);
  if (document.isPending) return <PageLoader label={t('Loading the reference…')} />;
  if (document.isError)
    return <ErrorState error={document.error} onRetry={() => void document.refetch()} />;
  const schemas = document.data.components?.schemas ?? {};
  return (
    <div>
      <div className="mb-4 flex flex-wrap items-center justify-between gap-x-6 gap-y-3">
        <input
          type="search"
          className="field max-w-sm"
          placeholder={t('Search, e.g. body weight or POST plan')}
          aria-label={t('Search the API reference')}
          value={text}
          onChange={(event) => setText(event.target.value)}
        />
        <a className="link text-[13px]" href={OPENAPI_URL} download="soretoday-openapi.json">
          {t('Download OpenAPI (JSON)')}
        </a>
      </div>
      {found.length === 0 ? (
        <p className="text-sm text-mu">{t('No call matches “{search}”.', { search })}</p>
      ) : (
        found.map((group) => (
          <Group key={group.id} group={group} schemas={schemas} isSearch={search.trim() !== ''} />
        ))
      )}
    </div>
  );
}
