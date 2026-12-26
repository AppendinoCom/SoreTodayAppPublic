import { Ban, CalendarClock, Copy, Info, MapPin, Pencil, Plus, Trash2 } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import type { Gym, GymNow } from '../api/types';
import { Menu } from '../ui/Menu';
import { NoticeLine } from '../ui/NoticeLine';
import { ROW, RowText, SettingsGroup } from '../ui/SettingsKit';
import { EmptyState, ErrorState, Spinner } from '../ui/States';
import { Status } from '../ui/Status';
import { DeleteGymDialog } from './DeleteGymDialog';
import { equipmentCount } from './equipment';
import { onlyTodayText } from './gymNow';
import { useGymNow, useGyms, useGymWrites } from './useGyms';
import { t } from '../text/text';

export const gymPath = (id: string): string => `/profile/gym/${encodeURIComponent(id)}`;
export const NEW_GYM_PATH = '/profile/gym/new';

type Writes = ReturnType<typeof useGymWrites>;

/** Where the lifter trains, said on its row; the button to train there on the others. */
function TrainHere({
  name,
  here,
  busy,
  onChoose,
}: {
  /** Null for training without a gym. */
  name: string | null;
  here: boolean;
  busy: boolean;
  onChoose: () => void;
}) {
  if (here) return <Status tone="ac">{t('Training here')}</Status>;
  return (
    <button
      type="button"
      className="btn btn-ghost btn-sm text-tx"
      aria-label={name === null ? t('Train without a gym') : t('Train at {name}', { name })}
      disabled={busy}
      onClick={onChoose}
    >
      {t('Train here')}
    </button>
  );
}

function GymRow({
  gym,
  trainHere,
  writes,
  onDelete,
}: {
  gym: Gym;
  trainHere: ReactNode;
  writes: Writes;
  onDelete: () => void;
}) {
  const navigate = useNavigate();
  return (
    <div className={ROW}>
      <Link
        to={gymPath(gym.id)}
        className="group flex min-w-0 flex-1 items-center gap-3.5 rounded-[7px] outline-offset-4 [&_span:first-child]:group-hover:underline"
      >
        <RowText
          icon={MapPin}
          tone="ac"
          title={gym.name}
          subtitle={equipmentCount(gym.items.length)}
        />
      </Link>
      {trainHere}
      <Menu
        label={t('Options of {name}', { name: gym.name })}
        items={[
          {
            label: t('Edit'),
            icon: <Pencil size={15} />,
            onSelect: () => navigate(gymPath(gym.id)),
          },
          {
            label: t('Duplicate'),
            icon: <Copy size={15} />,
            onSelect: () => writes.duplicate.mutate(gym.id),
          },
          {
            label: t('Delete gym'),
            icon: <Trash2 size={15} />,
            danger: true,
            ruled: true,
            onSelect: onDelete,
          },
        ]}
      />
    </div>
  );
}

/** What is worth knowing over the list: a gym for today only, or one that is not here yet. */
function GymNowNotice({ now, gyms, writes }: { now: GymNow; gyms: Gym[]; writes: Writes }) {
  const today = onlyTodayText(now, gyms);
  const usual = gyms.find(({ id }) => id === now.usual_gym_id);
  if (today)
    return (
      <NoticeLine
        icon={CalendarClock}
        className={ROW}
        actions={
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            disabled={writes.choose.isPending}
            onClick={() => writes.choose.mutate({ gym_id: usual?.id ?? null })}
          >
            {usual ? t('Back to {name}', { name: usual.name }) : t('Back to no gym')}
          </button>
        }
      >
        {today}
      </NoticeLine>
    );
  if (now.usual_gym_id === null || usual) return null;
  return (
    <NoticeLine icon={Info} tone="warn" className={ROW}>
      {t(
        'The gym you train at is not here yet. It may be on another device and will come with the next sync.',
      )}
    </NoticeLine>
  );
}

function AddGym({ className }: { className: string }) {
  return (
    <Link to={NEW_GYM_PATH} className={className}>
      <Plus size={14} /> {t('Add gym')}
    </Link>
  );
}

function GymRows({ gyms, now }: { gyms: Gym[]; now: GymNow }) {
  const writes = useGymWrites();
  const [deleting, setDeleting] = useState<Gym | null>(null);
  const trainHere = (id: string | null, name: string | null) => (
    <TrainHere
      name={name}
      here={(now.gym?.id ?? null) === id}
      busy={writes.choose.isPending}
      onChoose={() => writes.choose.mutate({ gym_id: id })}
    />
  );
  return (
    <>
      <GymNowNotice {...{ now, gyms, writes }} />
      {gyms.map((gym) => (
        <GymRow
          key={gym.id}
          gym={gym}
          trainHere={trainHere(gym.id, gym.name)}
          writes={writes}
          onDelete={() => setDeleting(gym)}
        />
      ))}
      <div className={ROW}>
        <RowText icon={Ban} title={t('No gym')} subtitle={t('Every exercise is offered')} />
        {trainHere(null, null)}
        <span className="w-[30px] shrink-0" aria-hidden />
      </div>
      <div className={ROW}>
        <AddGym className="link inline-flex items-center gap-1.5 text-[15px] lg:text-[13.5px]" />
      </div>
      <DeleteGymDialog gym={deleting} remove={writes.remove} onClose={() => setDeleting(null)} />
    </>
  );
}

function GymsBody() {
  const gyms = useGyms();
  const now = useGymNow();
  const failed = [gyms, now].find((query) => query.isError);
  if (failed) return <ErrorState error={failed.error} onRetry={() => void failed.refetch()} />;
  if (!gyms.data || !now.data)
    return (
      <div className={ROW}>
        <Spinner className="h-4 w-4 text-mu" />
      </div>
    );
  if (gyms.data.gyms.length === 0)
    return (
      <EmptyState
        icon={<MapPin />}
        title={t('No gym yet')}
        body={t('Add the place you train at and tick its equipment.')}
        action={<AddGym className="btn btn-secondary" />}
      />
    );
  return <GymRows gyms={gyms.data.gyms} now={now.data} />;
}

/** The lifter's gyms: which one they train at, and what each has (the app's Gyms). */
export function GymsSection() {
  return (
    <SettingsGroup
      label={t('Gyms')}
      description={t(
        'Exercises a gym has no equipment for stay out of your way, and suggested weights are ones it has.',
      )}
    >
      <GymsBody />
    </SettingsGroup>
  );
}
