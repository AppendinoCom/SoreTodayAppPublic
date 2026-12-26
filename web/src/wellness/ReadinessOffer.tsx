import { Leaf, Scale } from 'lucide-react';
import type { ReadinessToday } from '../api/types';
import { cn } from '../ui/cn';
import { useNotice } from '../ui/Notice';
import { NoticeLine } from '../ui/NoticeLine';
import {
  answeredLine,
  answeredNotice,
  choiceLabel,
  offerText,
  sessionName,
  type Choice,
  type Offer,
} from './offerText';
import { useAnswerReadiness, useReadinessToday } from './useReadiness';
import { t } from '../text/text';

function Buttons({
  offer: { kind, choices },
  busy,
  onPick,
}: {
  offer: Offer;
  busy: boolean;
  onPick: (choice: Choice) => void;
}) {
  return choices.map((choice) => (
    <button
      key={choice}
      type="button"
      disabled={busy}
      className={cn('btn', choice === 'asPlanned' ? 'btn-ghost' : 'btn-secondary')}
      onClick={() => onPick(choice)}
    >
      {choiceLabel(kind, choice)}
    </button>
  ));
}

/** What the day's Readiness asks, or the line of its answer with *Change*. */
export function ReadinessOfferView({
  day,
  session,
  smart = false,
  busy,
  onAnswer,
  className,
}: {
  day: ReadinessToday;
  /** What a session without a name of its own is called. */
  session: string;
  /** It is over a Smart workout, which needs nothing planned. */
  smart?: boolean;
  busy: boolean;
  onAnswer: (choice: Choice | null) => void;
  className?: string | undefined;
}) {
  const { offer } = day;
  if (offer) {
    const { title, body, note } = offerText(offer, sessionName(day, session));
    return (
      <section aria-label={title} className={className}>
        <NoticeLine
          icon={offer.kind === 'hold' ? Scale : Leaf}
          tone={offer.kind === 'hold' ? 'mu' : 'warn'}
        >
          <h3 className="font-semibold">{title}</h3>
          <p className="mt-0.5 max-w-2xl text-mu">
            {body} {note}
          </p>
          <div className="mt-2.5 flex flex-wrap items-center gap-2">
            <Buttons offer={offer} busy={busy} onPick={onAnswer} />
          </div>
        </NoticeLine>
      </section>
    );
  }
  const line = answeredLine(day, session, smart);
  if (line === null) return null;
  return (
    <NoticeLine icon={day.answer?.choice === 'hold' ? Scale : Leaf} className={className}>
      {line}
      {day.can_change && (
        <button
          type="button"
          className="link ml-3 text-[13px]"
          disabled={busy}
          onClick={() => onAnswer(null)}
        >
          {t('Change')}
        </button>
      )}
    </NoticeLine>
  );
}

/** The offer over the training it is about, on Home and on the Smart workout. */
export function ReadinessOffer({
  session,
  smart = false,
  className,
}: {
  session: string;
  smart?: boolean;
  className?: string;
}) {
  const { data: day } = useReadinessToday({ smart });
  const answer = useAnswerReadiness({ smart });
  const notice = useNotice();
  if (!day) return null;
  const pick = (choice: Choice | null) =>
    answer.mutate(choice, {
      onSuccess: () => {
        const said =
          choice && day.offer
            ? answeredNotice(day.offer.kind, choice, sessionName(day, session))
            : null;
        if (said) {
          notice.show(said, 'success', { label: t('Undo'), onClick: () => answer.mutate(null) });
        }
      },
    });
  return (
    <ReadinessOfferView
      {...{ day, session, smart, className }}
      busy={answer.isPending}
      onAnswer={pick}
    />
  );
}
