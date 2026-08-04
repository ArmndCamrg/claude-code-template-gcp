---
name: design-system
description: Use when building or styling any Route C premium data product UI — establishes design tokens, motion presets, component patterns, and accessibility/performance rules so dashboards share one distinctive visual language. Triggers on components, charts, layouts, theming, or animation in a React/Tailwind frontend.
---

# Design System Skill

Applies to **Route C — premium data product** (see the ux-ui skill). The dashboard is the
deliverable, so visual identity and motion are core value. Routes A and B do not need this skill.

## Non-negotiable rules

- **Never hardcode color, size, or duration.** Every value comes from a token. If a token is
  missing, add it to `tokens.css` — do not inline a hex, px, or ms literal.
- **Animate only `transform` and `opacity`.** Anything else (width, height, top, box-shadow,
  filter) triggers layout or paint and breaks the frame budget.
- **Respect `prefers-reduced-motion`.** Gate every animation with `useReducedMotion()`; the
  reduced path is a cut, not a slow fade.
- **Every component handles loading, empty, and error.** A component that only renders the happy
  path is unfinished. Skeletons for loading, an explanatory empty state, a recoverable error state.

## Tokens

Reference implementation: `tokens.css`. Consume via CSS variables, exposed to Tailwind through
`theme.extend`.

- **Color roles** — `bg`, `surface`, `surface-raised`, `border`, `text`, `text-muted`,
  `primary` (+ `primary-hover`, `primary-fg`), `success`, `warning`, `danger`, and a
  `neutral-50…950` scale. Semantic roles are what components use; the neutral scale exists to
  define those roles, not to be referenced directly.
- **Chart series** — `--chart-1…--chart-8`, derived from the same hue family so charts read as
  part of the product, not a library default.
- **Type scale** — `xs, sm, base, lg, xl, 2xl, 3xl, 4xl` with paired line heights. One display
  face for headings and numerals, one text face for body.
- **Spacing** — 4px base, `space-1` (4px) through `space-16` (64px). No off-scale margins.
- **Radii** — `sm, md, lg, xl, full`.
- **Shadows** — `sm, md, lg`, tuned separately per theme (dark mode leans on elevated surface
  color and border, not heavy drop shadows).
- **Motion** — durations `fast` (120ms), `base` (220ms), `slow` (400ms); easings `standard`,
  `entrance`, `exit`.

## Theming

Light and dark are the same variable names with different values. `:root` holds light,
`.dark` overrides. Tailwind runs in `darkMode: 'class'` and reads the variables:

```js
// tailwind.config.js
theme: { extend: { colors: { surface: 'var(--color-surface)', /* … */ } } }
```

Components never branch on theme. If a component needs `dark:` variants beyond what the tokens
give, the token set is incomplete.

## Component patterns

- **KPI tile** — label (text-muted, `sm`), value (display face, `3xl`, tabular numerals), delta
  with direction indicated by icon **and** color. On `surface`, `radius-lg`, `shadow-sm`.
- **Chart container** — title, optional subtitle, the chart, and a footnote line for source or
  grain. Fixed aspect ratio so the layout does not jump while data loads. Owns its own
  loading/empty/error states.
- **Table** — sticky header, right-aligned tabular numerals, zebra via `surface-raised`.
  Virtualize past 100 rows. Column sort state must be visible without hover.
- **One hero piece per view.** A single large visualization carries the view; everything else is
  sober support. Two heroes means neither is one.

## Data-viz styling

- Series colors come from `--chart-*`, assigned in order and held stable across views — the same
  series is the same color everywhere in the product.
- Axes, gridlines, and tick labels use `text-muted`; gridlines at low opacity, and only on the
  measure axis.
- Tooltips render on `surface-raised` with `border`, keyboard reachable, and never the only way
  to read a value.
- See the charts skill for chart-type selection and encoding decisions.

## Motion

Reference implementation: `motion.ts`. Use Motion (`motion/react`).

- **Named presets only** — `fadeInUp`, `scaleIn`, `staggerContainer`, `staggerItem`. Ad hoc
  inline `animate` objects drift; presets keep timing coherent across views.
- **Stagger lists** — KPI rows and card grids enter with `staggerContainer` / `staggerItem`.
  Cap the total sequence at ~400ms regardless of item count.
- **View changes** — wrap route or tab content in `AnimatePresence` with `mode="wait"` so exit
  completes before entrance.
- **Bundle size** — wrap the app in `LazyMotion` with `domAnimation` and use the `m` component
  rather than `motion`.
- Motion serves the data. If an animation delays reading a number, remove it.

## Accessibility & performance guardrails

- AA contrast (4.5:1 text, 3:1 large text and UI boundaries) in **both** themes. Verify chart
  series against `bg` and `surface`, not just against white.
- Never encode a series by color alone — pair with shape, dash pattern, or direct label.
- Every chart ships a tabular alternative (a toggle or an adjacent `<table>`), and the chart
  itself carries a text summary for screen readers.
- Manage focus across view transitions: move focus to the new view's heading, and never leave it
  on an unmounted node.
- 60fps budget. Animations run on the compositor; verify with DevTools paint flashing on the
  heaviest view.
- Lazy-load heavy chart libraries per route so the first view is not paying for every chart in
  the product.
