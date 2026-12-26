# Design standards

The app and the web are one product: calm, functional, and not a template. On a desktop the web is a
desktop application, not a wide phone.

## 1. What they share

- Accent, state and neutral colours, the typeface (Geist, Geist Mono for counters) and the names of
  things. The colours are in `app/lib/app/theme/palette.dart` and `web/src/styles.css`;
  `web/src/theme/tokens.test.ts` fails when they drift apart, so change both in one commit.
- The same thing has the same name in both. Numbers come from the API; the web does not compute them a
  second time.
- From `lg` (860 px) up the web has a layout and tokens of its own (§3). Below it looks like the app.

## 2. What we do not do

- No box with a coloured bar on one side, no tinted boxes for notices: a notice is a line of text with a
  small icon (`NoticeLine`).
- No coloured pills for states: a dot in the colour of the state and a word (`Status`).
- No gradients on text, buttons or cards; no glow, sparkles, coloured shadows or decorative badges.
- No emoji in place of icons. Icons are from `lucide-react` or the drawn set of the navigation.
- No hero blocks inside the portal, no card in a card.
- No filler: a subtitle that repeats the title, "Here you can manage your routines", exclamation marks. A
  label says what a thing is or what a button does. Sentences for developers do not belong in the UI.
- No motion for effect: only when something changes, at most 150 ms.
- Text is aligned left, numbers in tables right, in tabular figures.

## 3. Desktop (from `lg`)

- The page is flat, not a mosaic of cards. A section is a heading (13/600) with a hairline under it. Tables
  and lists have lines between rows and no card around them. Only a thing that floats (menu, dialog,
  palette, inspector) has a frame and a shadow.
- Base text 14 px, page title 18/600 in the top bar, table heads 12 px muted. Rows are about 40 px high,
  buttons and fields about 32 px.
- The accent is for the main action, a link and the selected row. At most one primary button on a page.
- Left panel 224 px: brand, search (⌘K), groups of links with drawn icons, the account at the bottom. A top
  bar (`PageHeader`) with the title and the actions stays while the page scrolls.
- Content is at most 1280 px wide. An overview is a main column and a side column of 320 px, which goes below
  the main one under 1180 px.
- Nothing overlaps or runs out from 360 px up. Long names are cut with dots, numbers never break.

## 4. The app

- A page has one main thing to do, within reach of the thumb. Tap targets are at least 44 pt.
- Light and dark, larger text and reduced motion all have to work; look at each before you send a change.
- Every number says its unit. Weights show what can really be loaded in the gym that is chosen.
