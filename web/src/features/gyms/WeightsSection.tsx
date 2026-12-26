import { useState } from 'react';
import type { EquipmentCatalogue, GymWeights } from '../../api/types';
import type { WeightKind } from '../../gyms/equipment';
import { withBands } from '../../gyms/weights/gymBands';
import { withPlates } from '../../gyms/weights/loadedWeights';
import { withPart, withUsualList } from '../../gyms/weights/weightLists';
import { WEIGHT_KIND_LABEL, weightKindSummary } from '../../gyms/weights/weightText';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { FoldRow } from '../../ui/FoldRow';
import { SectionCard } from '../../ui/States';
import { BandsEditor } from './weights/BandsEditor';
import { PlatesEditor, StackEditor } from './weights/LoadedEditors';
import { WeightListEditor } from './weights/WeightListEditor';
import { t } from '../../text/text';

interface WeightsSectionProps {
  /** The kinds the ticked equipment is loaded with. */
  kinds: readonly WeightKind[];
  weights: GymWeights | null;
  usual: EquipmentCatalogue['usual_weights'];
  onChange: (weights: GymWeights | null) => void;
}

/** The gym without what it says about a kind: the usual set again. */
const UNSAID: Record<WeightKind, (weights: GymWeights | null) => GymWeights | null> = {
  dumbbells: (weights) => withUsualList(weights, 'dumbbells'),
  kettlebells: (weights) => withUsualList(weights, 'kettlebells'),
  plates: (weights) => withPlates(weights, null),
  stack: (weights) => withPart(weights, 'stack', null),
  bands: (weights) => withBands(weights, []),
};

function KindEditor({
  kind,
  usual,
  ...rest
}: Omit<WeightsSectionProps, 'kinds'> & { kind: WeightKind }) {
  const { prefs } = usePreferences();
  const props = { ...rest, unit: prefs.weightUnit };
  if (kind === 'bands') return <BandsEditor {...props} />;
  if (kind === 'plates') return <PlatesEditor {...props} settings={prefs.plates} />;
  if (kind === 'stack') return <StackEditor {...props} usual={usual.stack} />;
  return <WeightListEditor {...props} kind={kind} usual={usual} />;
}

/** Which weights the gym has, by the equipment it has them for; one kind open at a time. */
export function WeightsSection({ kinds, weights, usual, onChange }: WeightsSectionProps) {
  const unit = usePreferences().prefs.weightUnit;
  const [open, setOpen] = useState<WeightKind | null>(null);
  if (kinds.length === 0) return null;
  return (
    <SectionCard title={t('Weights')}>
      <p className="mb-1 text-[13px] text-mu">
        {t('Suggested weights are rounded to the ones this gym has.')}
      </p>
      {kinds.map((kind) => (
        <FoldRow
          key={kind}
          title={WEIGHT_KIND_LABEL[kind]}
          summary={weightKindSummary(weights, kind, usual, unit)}
          open={open === kind}
          onToggle={() => setOpen(open === kind ? null : kind)}
        >
          <KindEditor {...{ kind, weights, usual, onChange }} />
          {kind !== 'plates' && weights?.[kind] !== undefined && (
            <button
              type="button"
              className="link mt-3 block text-[13px]"
              onClick={() => onChange(UNSAID[kind](weights))}
            >
              {kind === 'bands' ? t('Clear the list') : t('Use the usual set')}
            </button>
          )}
        </FoldRow>
      ))}
    </SectionCard>
  );
}
