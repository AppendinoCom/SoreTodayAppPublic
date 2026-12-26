import { GripVertical, Plus } from 'lucide-react';
import { useState } from 'react';
import { BAND_PALETTE } from '../gyms/weights/gymBands';
import { cn } from '../ui/cn';
import { Menu, type MenuItem } from '../ui/Menu';
import { Swatch } from '../ui/Swatch';
import { TextCell } from '../ui/TextCell';
import { useRowDrag } from '../ui/useRowDrag';
import {
  addChoice,
  moveChoice,
  recolorChoice,
  removeChoice,
  renameChoice,
  type ChoiceList,
  type ChoiceValue,
} from './choices';
import { t } from '../text/text';

/** The look of a field where the list stands: in the inspector, or in the phone's drawer. */
export interface ListProps {
  list: ChoiceList;
  onChange: (list: ChoiceList) => void;
  field: string;
}

const colourItems = (
  picked: string | undefined,
  pick: (hex: string | null) => void,
): MenuItem[] => [
  ...BAND_PALETTE.map(({ name, hex }) => ({
    label: name,
    icon: <Swatch color={hex} />,
    isPicked: hex === picked?.toUpperCase(),
    onSelect: () => pick(hex),
  })),
  {
    label: t('No colour'),
    isPicked: picked === undefined,
    ruled: true,
    onSelect: () => pick(null),
  },
];

function ValueRow({
  value,
  index,
  list,
  onChange,
  field,
  grip,
}: ListProps & {
  value: ChoiceValue;
  index: number;
  grip: ReturnType<ReturnType<typeof useRowDrag>['grip']>;
}) {
  const { label } = value;
  const items: MenuItem[] = [
    {
      label: t('Move up'),
      disabled: index === 0,
      onSelect: () => onChange(moveChoice(list, index, index - 1)),
    },
    {
      label: t('Move down'),
      disabled: index === list.values.length - 1,
      onSelect: () => onChange(moveChoice(list, index, index + 1)),
    },
    {
      label: t('Remove {label}', { label }),
      ruled: true,
      danger: true,
      onSelect: () => onChange(removeChoice(list, index)),
    },
  ];
  return (
    <div className="flex items-center gap-1 py-[3px]">
      <span {...grip} className="cursor-grab text-li max-lg:hidden" title={t('Drag to reorder')}>
        <GripVertical size={14} aria-hidden />
      </span>
      <Menu
        label={t('Colour of {label}', { label })}
        items={colourItems(value.color, (hex) => onChange(recolorChoice(list, index, hex)))}
        className="btn btn-ghost p-1.5 max-lg:p-2.5"
      >
        <Swatch color={value.color} className="max-lg:h-5 max-lg:w-5" />
      </Menu>
      <TextCell
        look={field}
        value={label}
        label={t('Name of {label}', { label })}
        isValid={(text) => text.trim() !== ''}
        onCommit={(text) => onChange(renameChoice(list, index, text))}
      />
      <Menu
        label={t('Options of {label}', { label })}
        items={items}
        className="btn btn-ghost p-1 max-lg:p-2.5"
      />
    </div>
  );
}

/** One more value at the end: typed, then Enter or the button. */
function NewValue({ list, onChange, field }: ListProps) {
  const [text, setText] = useState('');
  const add = () => {
    if (text.trim() === '') return;
    onChange(addChoice(list, text));
    setText('');
  };
  return (
    <form
      className="flex items-center gap-1.5 py-[3px]"
      onSubmit={(event) => {
        event.preventDefault();
        add();
      }}
    >
      <input
        className={field}
        aria-label={t('New value')}
        placeholder={t('New value, e.g. Green')}
        maxLength={60}
        value={text}
        onChange={(event) => setText(event.target.value)}
      />
      <button type="submit" className="btn btn-ghost btn-sm shrink-0" disabled={text.trim() === ''}>
        <Plus size={14} /> {t('Add')}
      </button>
    </form>
  );
}

/** The values of a list in order, each with its colour and name, and a field for one more. */
export function ChoiceValueRows(props: ListProps) {
  const { list, onChange } = props;
  const drag = useRowDrag((from, to) => onChange(moveChoice(list, from, to)));
  return (
    <>
      {list.values.length === 0 && (
        <p className="py-1 text-[13px] text-mu">{t('Add the values you pick from, in order.')}</p>
      )}
      <ol>
        {list.values.map((value, index) => (
          <li
            // By place: a name may stand there twice, and a renamed row stays the same row.
            key={index}
            {...drag.row(index)}
            className={cn(drag.over === index && 'shadow-[inset_0_2px_0_var(--ac)]')}
          >
            <ValueRow {...props} {...{ value, index }} grip={drag.grip(index)} />
          </li>
        ))}
      </ol>
      <NewValue {...props} />
    </>
  );
}
