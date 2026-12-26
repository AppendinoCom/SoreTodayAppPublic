import { Check, ChevronDown, MapPin } from 'lucide-react';
import { useNavigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthProvider';
import { Menu, type MenuItem } from '../ui/Menu';
import { gymNowName, todayOptions, type GymOption } from './gymNow';
import { gymPath, NEW_GYM_PATH } from './GymsSection';
import { useEquipment, useGymNow, useGyms, useGymWrites } from './useGyms';
import { t } from '../text/text';

const TITLE = t('Where do you train today?');

/** The menu under the name of the gym: today's choice, then what lasts. */
function useSwitchItems(): MenuItem[] {
  const navigate = useNavigate();
  const { choose } = useGymWrites();
  const gyms = useGyms().data?.gyms ?? [];
  const travel = useEquipment().data?.travel ?? [];
  const now = useGymNow().data;
  if (!now) return [];
  const { own, away } = todayOptions(now, gyms, travel);
  const item = ({ label, choice, here }: GymOption): MenuItem => ({
    label,
    icon: here ? <Check size={15} /> : <span className="w-[15px]" aria-hidden />,
    onSelect: () => !here && choose.mutate(choice),
  });
  const under = (heading: string, options: GymOption[]) =>
    options.map((option, index) => ({ ...item(option), ...(index === 0 && { heading }) }));
  const today = gyms.find(({ id }) => id === now.gym?.id);
  const lasting = [
    ...(now.only_today && today
      ? [
          {
            label: t('Make {name} your usual gym', { name: today.name }),
            onSelect: () => choose.mutate({ gym_id: today.id }),
          },
        ]
      : []),
    ...(today ? [{ label: t('Edit gym'), onSelect: () => navigate(gymPath(today.id)) }] : []),
    { label: t('New gym'), onSelect: () => navigate(NEW_GYM_PATH) },
    { label: t('Manage gyms'), onSelect: () => navigate('/profile/gym') },
  ];
  return [
    ...under(TITLE, own),
    ...under(t('Travelling today'), away),
    ...lasting.map((each, index) => ({ ...each, ruled: index === 0 })),
  ];
}

/**
 * The gym trained at, with a menu to train elsewhere today. Not shown before there is a gym, nor
 * to a coach looking at a client.
 */
export function GymSwitch({ className }: { className?: string }) {
  const { activeClient } = useAuth();
  const gyms = useGyms().data?.gyms ?? [];
  const now = useGymNow().data;
  const items = useSwitchItems();
  if (!now || activeClient !== null || (gyms.length === 0 && now.gym === null)) return null;
  return (
    <Menu
      label={`${TITLE} ${gymNowName(now)}`}
      items={items}
      className={className ?? 'btn btn-ghost min-w-0 text-tx'}
    >
      <MapPin size={15} className="shrink-0 text-mu" aria-hidden />
      <span className="min-w-0 max-w-44 truncate lg:max-xl:max-w-24">{gymNowName(now)}</span>
      <ChevronDown size={14} className="shrink-0 text-mu" aria-hidden />
    </Menu>
  );
}
