import type { ReactNode } from 'react';
import { useGymNow } from '../gyms/useGyms';
import { OptionMenu } from '../ui/OptionMenu';
import { Segmented } from '../ui/Segmented';
import { Swatch } from '../ui/Swatch';
import {
  choiceText,
  isGymBands,
  listAtGym,
  ownList,
  valueNamed,
  withBandRole,
  withTarget,
  type BandRole,
  type Direction,
} from './choices';
import { ChoiceSources } from './ChoiceSources';
import { ChoiceValueRows, type ListProps } from './ChoiceValueRows';
import { t } from '../text/text';

const Named = ({ label, children }: { label: string; children: ReactNode }) => (
  <div className="py-1">
    <span className="mb-0.5 block text-[13px] text-mu">{label}</span>
    {children}
  </div>
);

const ROLES: readonly { value: BandRole; label: string; help: string }[] = [
  {
    value: 'assistance',
    label: t('Assists'),
    help: t('A lighter band is harder; no band is hardest.'),
  },
  {
    value: 'resistance',
    label: t('Is the load'),
    help: t('A heavier band is harder. One band per set.'),
  },
];

/** A list that stands for the gym's bands: what the band does and which one the plan aims at. */
function GymBandFields({ list, onChange, field }: ListProps) {
  const atGym = listAtGym(list, useGymNow().data?.gym?.weights);
  const role = list.band ?? 'resistance';
  const target = valueNamed(atGym, list.target);
  return (
    <>
      <Named label={t('The band')}>
        <Segmented
          options={ROLES}
          value={role}
          onChange={(band) => onChange(withBandRole(list, band))}
        />
        <p className="mt-1 text-xs text-mu">{ROLES.find(({ value }) => value === role)?.help}</p>
      </Named>
      <Named label={t('Target band')}>
        <OptionMenu
          label={t('Target band')}
          className={field}
          value={target?.label ?? list.target ?? ''}
          options={[
            { value: '', label: t('None') },
            ...atGym.values.map(({ label, color }) => ({
              value: label,
              label: choiceText(label),
              icon: <Swatch color={color} />,
            })),
          ]}
          onPick={(label) => onChange(withTarget(list, label || null))}
        />
      </Named>
      <p className="mt-1 text-xs text-mu">
        {t(
          'Each set picks one of the bands of the gym you train at, lightest to heaviest. A gym without listed bands offers plain colours.',
        )}
      </p>
      <button
        type="button"
        className="link mt-2 text-[13px]"
        onClick={() => onChange(ownList(atGym))}
      >
        {t('Use an own list instead')}
      </button>
    </>
  );
}

const DIRECTIONS: readonly { value: Direction; label: string }[] = [
  { value: 'harder', label: t('Harder') },
  { value: 'easier', label: t('Easier') },
];

/** The list the load of a set is picked from: its values, or the bands of the gym. */
export function ChoiceListEditor(props: ListProps) {
  const { list, onChange } = props;
  return (
    <div>
      {isGymBands(list) ? (
        <GymBandFields {...props} />
      ) : (
        <>
          <Named label={t('Values, in order')}>
            <ChoiceValueRows {...props} />
          </Named>
          <Named label={t('Further down the list is')}>
            <Segmented
              options={DIRECTIONS}
              value={list.laterIs}
              onChange={(laterIs) => onChange({ ...list, laterIs })}
            />
          </Named>
        </>
      )}
      <ChoiceSources list={list} onChange={onChange} />
    </div>
  );
}
