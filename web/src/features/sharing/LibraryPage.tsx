import { useInfiniteQuery } from '@tanstack/react-query';
import { Search, UserRound } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import type { PublicShareSummary } from '../../api/types';
import { DataTable, type Column } from '../../ui/DataTable';
import { Spinner } from '../../ui/States';
import { describeShare, shownMuscles } from '../../sharing/planPreview';
import { PublicShell } from './PublicShell';
import { fetchLibraryPage, shareKeys } from '../../sharing/shareApi';
import { t } from '../../text/text';

const LIBRARY_COLUMNS: readonly Column<PublicShareSummary>[] = [
  {
    key: 'name',
    header: t('Plan'),
    className: 'max-w-0 w-[34%] truncate font-medium',
    cell: (share) => share.name,
  },
  { key: 'what', header: t('What'), className: 'whitespace-nowrap text-mu', cell: describeShare },
  {
    key: 'muscles',
    header: t('Muscles'),
    className: 'max-w-0 w-[32%] truncate text-mu',
    cell: (share) => shownMuscles(share.summary.muscles).join(', '),
  },
  {
    key: 'author',
    header: t('Author'),
    className: 'max-w-0 w-[16%] truncate text-mu',
    cell: (share) => share.author_name ?? '',
  },
];

/** A shared plan as a card, below `lg`. */
function LibraryCard({ share }: { share: PublicShareSummary }) {
  return (
    <Link
      to={`/p/${share.slug}`}
      className="card flex flex-col gap-2 p-4 transition-colors hover:border-bds"
    >
      <span className="eyebrow">{describeShare(share)}</span>
      <span className="text-card-title">{share.name}</span>
      {share.summary.muscles.length > 0 && (
        <span className="text-xs text-mu">{shownMuscles(share.summary.muscles).join(' · ')}</span>
      )}
      {share.author_name && (
        <span className="mt-auto inline-flex items-center gap-1 pt-1 text-xs text-mu">
          <UserRound size={13} aria-hidden /> {share.author_name}
        </span>
      )}
    </Link>
  );
}

/** Waits until typing stops, so the library is not asked for every letter. */
function useSettled(value: string, ms = 300): string {
  const [settled, setSettled] = useState(value);
  useEffect(() => {
    const timer = window.setTimeout(() => setSettled(value), ms);
    return () => window.clearTimeout(timer);
  }, [value, ms]);
  return settled;
}

function useLibrary(q: string) {
  return useInfiniteQuery({
    queryKey: shareKeys.library(q.trim()),
    queryFn: ({ pageParam }) => fetchLibraryPage(q, pageParam),
    initialPageParam: null as string | null,
    getNextPageParam: (page) => page.next_cursor,
  });
}

function SearchField({ value, onChange }: { value: string; onChange: (value: string) => void }) {
  return (
    <label className="relative mb-5 block max-w-md">
      <span className="sr-only">{t('Search the library')}</span>
      <Search size={16} className="absolute left-3 top-1/2 -translate-y-1/2 text-li" aria-hidden />
      <input
        className="field pl-9"
        type="search"
        placeholder={t('Search by name or author')}
        value={value}
        onChange={(event) => onChange(event.target.value)}
      />
    </label>
  );
}

/** `/library`: programs and routines their authors listed, for anyone to open and add. */
export function LibraryPage() {
  const [params, setParams] = useSearchParams();
  const [text, setText] = useState(params.get('q') ?? '');
  const q = useSettled(text);
  useEffect(() => {
    setParams(q.trim() ? { q: q.trim() } : {}, { replace: true });
  }, [q, setParams]);
  const query = useLibrary(q);
  const shares = query.data?.pages.flatMap((page) => page.shares) ?? [];
  return (
    <PublicShell>
      <header className="mb-5 space-y-2 lg:mb-4 lg:space-y-0.5">
        <h1 className="text-screen-title lg:text-page-title">{t('Library')}</h1>
        <p className="text-sm text-mu lg:text-[13px]">
          {t('Programs and routines lifters chose to share')}
        </p>
      </header>
      <SearchField value={text} onChange={setText} />
      {query.isPending ? (
        <Spinner />
      ) : query.isError ? (
        <p className="text-sm text-rd">{t('Could not load the library. Try again in a minute.')}</p>
      ) : shares.length === 0 ? (
        <p className="text-sm text-mu">
          {q.trim() ? t('Nothing matches “{q}”.', { q: q.trim() }) : t('Nothing is listed yet.')}
        </p>
      ) : (
        <>
          <DataTable
            label={t('Library')}
            columns={LIBRARY_COLUMNS}
            rows={shares}
            rowKey={(share) => share.slug}
            rowHref={(share) => `/p/${share.slug}`}
          />
          <div className="grid gap-3 sm:grid-cols-2 lg:hidden">
            {shares.map((share) => (
              <LibraryCard key={share.slug} share={share} />
            ))}
          </div>
        </>
      )}
      {query.hasNextPage && (
        <div className="mt-5 flex justify-center">
          <button
            type="button"
            className="btn btn-secondary"
            disabled={query.isFetchingNextPage}
            onClick={() => void query.fetchNextPage()}
          >
            {query.isFetchingNextPage && <Spinner />} {t('Show more')}
          </button>
        </div>
      )}
    </PublicShell>
  );
}
