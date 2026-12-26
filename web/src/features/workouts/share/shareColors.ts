/**
 * The app's colours the image is drawn in (`AppPalette` in app/lib/app/theme/palette.dart), light
 * or dark whatever the page is in: a canvas cannot read the tokens of the other theme.
 */
export const SHARE_COLORS = {
  light: {
    ...{ bgTop: '#eaf4f3', bgBottom: '#f7f8f7', card: '#ffffff', bd: '#0000000a' },
    ...{ divider: '#00000008', tx: '#1a1d21', mu: '#6b7280', acd: '#2f7272', am: '#d4a017' },
  },
  dark: {
    ...{ bgTop: '#121315', bgBottom: '#141a1a', card: '#1c1d20', bd: '#ffffff14' },
    ...{ divider: '#ffffff14', tx: '#f2f3f5', mu: '#9ca3af', acd: '#8fd0d0', am: '#e3b341' },
  },
} as const;

export type ShareTheme = keyof typeof SHARE_COLORS;
export type ShareColor = keyof (typeof SHARE_COLORS)['light'];
