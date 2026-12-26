import { Check, Flag, Link2Off, Plus, Smartphone, UserRound } from 'lucide-react';
import { Link, useParams } from 'react-router-dom';
import { ApiProblem } from '../../api/client';
import type { PublicShare } from '../../api/types';
import { formatDateTime } from '../../lib/format';
import { CopyField } from '../../ui/CopyKit';
import { EmptyState, Spinner } from '../../ui/States';
import { appLinkOf } from '../../sharing/appLink';
import {
  describeShare,
  planPreviewOf,
  shownMuscles,
  type PreviewDay,
} from '../../sharing/planPreview';
import { PublicShell } from './PublicShell';
import { QrCode } from '../../sharing/QrCode';
import { reportLinkOf } from '../../sharing/reportLink';
import { usePublicShare } from '../../sharing/shareApi';
import { openPathOf, useAddToAccount } from './useAddToAccount';
import { t } from '../../text/text';

function DayCard({ day }: { day: PreviewDay }) {
  return (
    <section className="card overflow-hidden lg:py-0" aria-label={day.name}>
      <h3 className="section-head border-b border-divider px-4 py-3 text-card-title">{day.name}</h3>
      {day.rows.length === 0 ? (
        <p className="px-4 py-3 text-sm text-mu lg:px-0">{t('Rest or empty day')}</p>
      ) : (
        <ol className="card-rows">
          {day.rows.map((row) => (
            <li
              key={row.id}
              className="px-4 py-3 lg:grid lg:grid-cols-[minmax(0,1fr)_auto] lg:gap-x-4 lg:py-2"
            >
              <span className="block text-[15px] font-medium lg:text-[13.5px]">{row.name}</span>
              <span className="mt-0.5 block text-xs tabular-nums text-mu lg:mt-0 lg:text-right lg:text-[13px]">
                {row.sets}
              </span>
              {row.muscles && <span className="block text-xs text-mu">{row.muscles}</span>}
            </li>
          ))}
        </ol>
      )}
    </section>
  );
}

function AddPanel({ slug }: { slug: string }) {
  const add = useAddToAccount(slug);
  const { state } = add;
  if (state.kind === 'managed') {
    return (
      <p className="text-sm text-mu">
        {t(
          '{coach} manages your plan, so plans are added to your account by them. Send them this link.',
          { coach: state.coach },
        )}
      </p>
    );
  }
  if (state.kind === 'added') {
    return (
      <div className="space-y-3">
        <p className="flex items-center gap-2 text-sm font-medium">
          <Check size={16} className="text-gr" aria-hidden />
          {state.forClient
            ? t('Added to {client}’s account', { client: state.forClient })
            : t('Added to your account')}
        </p>
        <Link to={openPathOf(state.result)} className="btn btn-secondary w-full">
          {t('Open it')}
        </Link>
      </div>
    );
  }
  return (
    <div className="space-y-2">
      <button
        type="button"
        className="btn btn-primary w-full"
        disabled={add.busy}
        onClick={add.start}
      >
        {add.busy ? <Spinner /> : <Plus size={16} />}
        {state.kind === 'ready' && state.forClient
          ? t('Add to {client}’s account', { client: state.forClient })
          : t('Add to my account')}
      </button>
      {state.kind === 'signed_out' && (
        <p className="text-xs text-mu">{t('You sign in first; the plan is added right after.')}</p>
      )}
      {add.error && (
        <p className="text-xs text-rd" role="alert">
          {add.error instanceof Error ? add.error.message : t('Could not add the plan')}
        </p>
      )}
    </div>
  );
}

/** Add and Open in the app: between the title and the days on a phone, beside the title wide. */
function ActionsCard({ share }: { share: PublicShare }) {
  return (
    <div className="card space-y-4 self-start p-4">
      <AddPanel slug={share.slug} />
      <a href={appLinkOf(share.url)} className="btn btn-secondary w-full">
        <Smartphone size={16} /> {t('Open in the app')}
      </a>
    </div>
  );
}

/** The QR code and the link, to pass the plan on, and reporting it: after the days on a phone. */
function QrCard({ share }: { share: PublicShare }) {
  return (
    <div className="card flex flex-col items-center gap-3 self-start p-4 lg:items-start">
      <QrCode value={share.url} label={t('QR code of this page')} size={168} />
      <p className="text-center text-xs text-mu lg:text-left">
        {t('Scan with a phone to open this plan there.')}
      </p>
      <CopyField label={t('Link')} value={share.url} />
      <a href={reportLinkOf(share.url)} className="btn btn-ghost btn-sm">
        <Flag size={14} aria-hidden /> {t('Report this plan')}
      </a>
    </div>
  );
}

function SharedPlan({ share }: { share: PublicShare }) {
  const preview = planPreviewOf(share);
  return (
    <div className="grid gap-6 lg:grid-cols-[minmax(0,1fr)_260px] lg:grid-rows-[auto_1fr] lg:gap-x-12">
      <div className="contents">
        <header className="min-w-0 space-y-2">
          <p className="eyebrow">{describeShare(share)}</p>
          <h1 className="text-screen-title break-words lg:text-[28px]">{share.name}</h1>
          <p className="flex flex-wrap items-center gap-x-3 gap-y-1 text-sm text-mu">
            {share.author_name && (
              <span className="inline-flex items-center gap-1">
                <UserRound size={14} aria-hidden /> {share.author_name}
              </span>
            )}
            <span>{t('Updated {when}', { when: formatDateTime(share.updated_at) })}</span>
          </p>
          {share.summary.muscles.length > 0 && (
            <p className="text-sm text-mu">{shownMuscles(share.summary.muscles).join(' · ')}</p>
          )}
          {preview.weeks.length > 0 && (
            <p className="text-sm text-mu">
              {t(
                '{count, plural, one{{count} week: {weeks}. Shown below as in week 1.} other{{count} weeks: {weeks}. Shown below as in week 1.}}',
                { count: preview.weeks.length, weeks: preview.weeks.join(', ') },
              )}
            </p>
          )}
        </header>
        <ActionsCard share={share} />
        <div className="min-w-0 space-y-4 lg:space-y-8">
          {preview.days.map((day) => (
            <DayCard key={day.id} day={day} />
          ))}
        </div>
      </div>
      <QrCard share={share} />
    </div>
  );
}

/** `/p/:slug`: a shared program or routines, for anyone, signed in or not. */
export function SharedPlanPage() {
  const { slug = '' } = useParams();
  const query = usePublicShare(slug);
  let body;
  if (query.isPending) body = <Spinner />;
  else if (query.isError) {
    const gone = query.error instanceof ApiProblem && query.error.status === 404;
    body = (
      <EmptyState
        icon={<Link2Off />}
        title={gone ? t('This link no longer works') : t('Could not load this plan')}
        body={
          gone
            ? t('Its owner took it down, or the address is mistyped.')
            : t('Check your connection and try again.')
        }
        action={
          <Link to="/library" className="btn btn-secondary">
            {t('Browse the library')}
          </Link>
        }
      />
    );
  } else body = <SharedPlan share={query.data} />;
  return <PublicShell>{body}</PublicShell>;
}
