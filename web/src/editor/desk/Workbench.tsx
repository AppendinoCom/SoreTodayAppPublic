import { useState, type CSSProperties, type KeyboardEvent, type ReactNode } from 'react';
import { cn } from '../../ui/cn';
import { clampWidth, PANES, readWidths, writeWidths, type Pane } from './paneWidths';
import { t } from '../../text/text';

/** The line between two panes: dragged with the pointer or moved with the arrow keys. */
function PaneEdge({
  pane,
  label,
  width,
  onWidth,
}: {
  pane: Pane;
  label: string;
  width: number;
  onWidth: (width: number) => void;
}) {
  // The plan pane grows to the right, the detail pane to the left.
  const sign = pane === 'plan' ? 1 : -1;
  const [from, setFrom] = useState<{ x: number; width: number } | null>(null);
  const onKeyDown = (event: KeyboardEvent) => {
    const step = { ArrowRight: 16, ArrowLeft: -16 }[event.key];
    if (step === undefined && event.key !== 'Home') return;
    event.preventDefault();
    onWidth(step === undefined ? PANES[pane].usual : width + sign * step);
  };
  return (
    <div
      role="separator"
      tabIndex={0}
      aria-orientation="vertical"
      aria-label={label}
      aria-valuenow={width}
      aria-valuemin={PANES[pane].least}
      aria-valuemax={PANES[pane].most}
      title={t('Drag to resize, double-click for the usual width')}
      className={cn(
        'absolute inset-y-0 z-10 w-2 cursor-col-resize touch-none outline-none after:absolute after:inset-y-0 after:left-1/2 after:w-px hover:after:bg-line-strong focus-visible:after:w-0.5 focus-visible:after:bg-ac',
        pane === 'plan' ? '-right-1' : '-left-1',
        from && 'after:w-0.5 after:bg-ac',
      )}
      onPointerDown={(event) => {
        event.currentTarget.setPointerCapture(event.pointerId);
        setFrom({ x: event.clientX, width });
      }}
      onPointerMove={(event) => from && onWidth(from.width + sign * (event.clientX - from.x))}
      onPointerUp={() => setFrom(null)}
      onPointerCancel={() => setFrom(null)}
      onDoubleClick={() => onWidth(PANES[pane].usual)}
      onKeyDown={onKeyDown}
    />
  );
}

/**
 * The editor's page: the plan on the left, the day in the middle and what is picked on the right,
 * each scrolling on its own. Under `wide` there is no room for three, so the detail lies over the
 * day and only while `detailOpen`.
 */
export function Workbench({
  notice,
  plan,
  detail,
  detailOpen,
  children,
}: {
  notice?: ReactNode;
  plan: ReactNode | null;
  detail: ReactNode;
  detailOpen: boolean;
  children: ReactNode;
}) {
  const [widths, setWidths] = useState(() => readWidths(localStorage));
  const setWidth = (pane: Pane) => (width: number) => {
    const next = { ...widths, [pane]: clampWidth(pane, width) };
    setWidths(next);
    writeWidths(localStorage, next);
  };
  const style = { '--plan': `${widths.plan}px`, '--detail': `${widths.detail}px` } as CSSProperties;
  return (
    <div data-workbench className="flex min-h-0 flex-1 flex-col">
      {notice}
      <div className="relative flex min-h-0 flex-1" style={style}>
        {plan && (
          <div className="relative w-[var(--plan)] shrink-0 border-r border-line">
            <div className="scrollbar-thin h-full overflow-y-auto p-2.5">{plan}</div>
            <PaneEdge
              pane="plan"
              label={t('Width of the plan')}
              width={widths.plan}
              onWidth={setWidth('plan')}
            />
          </div>
        )}
        <div className="scrollbar-thin min-w-0 flex-1 overflow-y-auto">{children}</div>
        <aside
          aria-label={t('Details')}
          className={cn(
            'w-[var(--detail)] shrink-0 border-l border-line bg-side wide:relative wide:block',
            'max-wide:absolute max-wide:inset-y-0 max-wide:right-0 max-wide:z-20 max-wide:shadow-[var(--shadow-float)]',
            !detailOpen && 'max-wide:hidden',
          )}
        >
          <div className="scrollbar-thin h-full overflow-y-auto px-5 pb-8 pt-4">{detail}</div>
          <PaneEdge
            pane="detail"
            label={t('Width of the details')}
            width={widths.detail}
            onWidth={setWidth('detail')}
          />
        </aside>
      </div>
    </div>
  );
}
