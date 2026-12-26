import { Trash2 } from 'lucide-react';
import { useState } from 'react';
import { useAuth } from '../auth/AuthProvider';
import { usePreferences } from '../prefs/PreferencesProvider';
import { AskDialog } from '../ui/AskDialog';
import { TextField } from '../ui/Fields';
import { useNotice } from '../ui/Notice';
import { Modal } from '../ui/Overlay';
import { Swatch } from '../ui/Swatch';
import {
  builtInList,
  gymBandList,
  SAVED_LISTS,
  savedLists,
  withoutSavedList,
  withSavedList,
  type ChoiceList,
} from './choices';
import { t } from '../text/text';

/** The lists the lifter saved for other plans; a coach reads the client's and keeps none there. */
function useSavedLists() {
  const { raw, update } = usePreferences();
  const lists = savedLists(raw[SAVED_LISTS]);
  return {
    lists,
    canKeep: useAuth().activeClient === null,
    keep: (list: ChoiceList, name: string) =>
      update({ [SAVED_LISTS]: withSavedList(lists, list, name) }),
    remove: (name: string) => update({ [SAVED_LISTS]: withoutSavedList(lists, name) }),
  };
}

const READY: readonly { heading: string; lists: readonly { name: string; list: ChoiceList }[] }[] =
  [
    {
      heading: t("This gym's bands"),
      lists: [
        { name: t("Gym's bands, assisting"), list: gymBandList('assistance') },
        { name: t("Gym's bands as the load"), list: gymBandList('resistance') },
      ],
    },
    {
      heading: t('Built in'),
      lists: [
        { name: t('Assistance bands (colours)'), list: builtInList('assistanceBands') },
        { name: t('Resistance bands (colours)'), list: builtInList('resistanceBands') },
      ],
    },
  ];

function summaryOf({ values, laterIs }: ChoiceList): string {
  const count = t('{count, plural, one{{count} value} other{{count} values}}', {
    count: values.length,
  });
  const direction = laterIs === 'harder' ? t('harder down the list') : t('easier down the list');
  return `${count} · ${direction}`;
}

function ListRow({
  name,
  list,
  onPick,
  onRemove,
}: {
  name: string;
  list: ChoiceList;
  onPick: () => void;
  onRemove?: (() => void) | undefined;
}) {
  return (
    <li className="flex items-center gap-1 border-b border-divider last:border-b-0">
      <button
        type="button"
        className="min-w-0 flex-1 rounded-control py-2 text-left hover:text-ac"
        onClick={onPick}
      >
        <span className="block truncate text-sm">{name}</span>
        <span className="flex flex-wrap items-center gap-1 text-xs text-mu">
          {list.values.map((value, index) => (
            <Swatch key={index} color={value.color} className="h-2.5 w-2.5" />
          ))}
          <span className="ml-1">{summaryOf(list)}</span>
        </span>
      </button>
      {onRemove && (
        <button
          type="button"
          className="btn btn-ghost btn-icon"
          aria-label={t('Delete {name}', { name })}
          title={t('Delete {name}', { name })}
          onClick={onRemove}
        >
          <Trash2 size={15} />
        </button>
      )}
    </li>
  );
}

/** Lists to start from: the bands of the gym, the built-in ones and the lifter's own. */
function PickList({
  onPick,
  onClose,
}: {
  onPick: (list: ChoiceList) => void;
  onClose: () => void;
}) {
  const saved = useSavedLists();
  const own = saved.lists.map((list) => ({ name: list.name, list }));
  const groups = [...READY, ...(own.length > 0 ? [{ heading: t('Your lists'), lists: own }] : [])];
  return (
    <Modal open title={t('Use a list')} onClose={onClose}>
      {groups.map(({ heading, lists }) => (
        <section key={heading} className="mb-4 last:mb-0">
          <h3 className="text-[13px] text-mu">{heading}</h3>
          <ul>
            {lists.map(({ name, list }) => (
              <ListRow
                key={name}
                {...{ name, list }}
                onPick={() => onPick(list)}
                onRemove={
                  lists === own && saved.canKeep ? () => void saved.remove(name) : undefined
                }
              />
            ))}
          </ul>
        </section>
      ))}
    </Modal>
  );
}

function SaveList({ list, onClose }: { list: ChoiceList; onClose: () => void }) {
  const [name, setName] = useState('');
  const saved = useSavedLists();
  const notice = useNotice();
  const onConfirm = () => {
    onClose();
    // Said at once; should the server refuse it, that takes its place.
    notice.show(t('Saved as {name}', { name: name.trim() }));
    void saved.keep(list, name);
  };
  return (
    <AskDialog
      title={t('Save this list')}
      confirm={t('Save')}
      ready={name.trim() !== ''}
      onConfirm={onConfirm}
      onClose={onClose}
    >
      <p className="mb-3 text-sm text-mu">
        {t('Saved lists can be used in any plan. Each plan keeps its own copy.')}
      </p>
      <TextField
        label={t('List name')}
        autoFocus
        maxLength={60}
        value={name}
        onChange={(event) => setName(event.target.value)}
      />
    </AskDialog>
  );
}

/** Starts the list from another one, or keeps it for other plans. */
export function ChoiceSources({
  list,
  onChange,
}: {
  list: ChoiceList;
  onChange: (list: ChoiceList) => void;
}) {
  const [asked, setAsked] = useState<'use' | 'save' | null>(null);
  const { canKeep } = useSavedLists();
  const close = () => setAsked(null);
  return (
    <div className="mt-1 flex flex-wrap gap-x-4 gap-y-1 text-[13px]">
      <button type="button" className="link" onClick={() => setAsked('use')}>
        {t('Use a list')}
      </button>
      {canKeep && list.values.length > 0 && (
        <button type="button" className="link" onClick={() => setAsked('save')}>
          {t('Save list')}
        </button>
      )}
      {asked === 'use' && (
        <PickList
          onClose={close}
          onPick={(picked) => {
            onChange(picked);
            close();
          }}
        />
      )}
      {asked === 'save' && <SaveList list={list} onClose={close} />}
    </div>
  );
}
