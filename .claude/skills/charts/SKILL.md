---
name: charts
description: Use when building data visualizations in a Route C premium data product — choosing a chart type, encoding data, or implementing a chart. Establishes when to use visx (custom hero pieces) vs Recharts (standard charts), and enforces accessible, token-driven chart styling. Triggers on charts, graphs, plots, or dashboards in React.
---

# Charts Skill

Applies to **Route C — premium data product** (see the ux-ui skill). Styling and accessibility
rules here extend the design-system skill's data-viz and guardrail sections.

## Library choice

- **Recharts** for standard charts — line, bar, area, simple pie. This is the ~70% case; do not
  reinvent axes, scales, or tooltips that a mature library already gets right.
- **visx** for the **one hero visualization per view** — custom or non-standard encodings,
  bespoke layouts, interactions Recharts can't express. Building on primitives costs more time, so
  reserve it for the piece that actually differentiates the product.
- **Raw D3** only for a layout or scale visx doesn't expose comfortably (e.g. an unusual force
  simulation or geo projection). Drop to this level, not around visx's abstractions.
- **Anti-patterns**: reaching for visx on every chart (over-engineering, slower to ship, no
  payoff on the charts nobody lingers on); using Recharts for the hero piece (reads as generic,
  undermines the "dashboard is the product" premise).

## Chart-type selection

Match the question being asked, not habit:

- **Trend over time** → line chart
- **Comparison across categories** → bar chart
- **Composition / part-to-whole over time** → stacked bar or stacked area
- **Correlation between two measures** → scatter plot
- **Distribution of a single measure** → histogram
- **Part-to-whole, single snapshot** → pie/donut, but only up to ~4 slices; beyond that a bar
  chart reads faster and avoids near-indistinguishable wedge angles.

## Token-driven styling

Pull all styling from the design-system tokens — no hardcoded chart colors:

- Series colors come from `--chart-1` through `--chart-8`, assigned in order and held **stable
  across views** — the same series is always the same color throughout the product.
- Axes, gridlines, and tick labels use `text-muted`.
- Gridlines render at low opacity, and only on the measure axis (never the category axis).
- Tooltips render on `surface-raised` with a `border`, matching the design-system component
  pattern.

## Accessibility (non-negotiable)

These carry over from the design-system guardrails and apply to every chart, standard or hero:

- **Never encode by color alone.** Pair each series with shape, dash pattern, or a direct label.
- **Every chart ships a tabular alternative** — a toggle to a `<table>` or an adjacent table —
  so the data is reachable without parsing the visual encoding.
- **`role="img"` with an `aria-label` describing the insight, not the chart type.** Not "bar
  chart of revenue" — "Revenue grew 18% quarter over quarter, led by the enterprise segment."
- **Tooltips must be keyboard-reachable**, not hover-only.

## Performance

- Memoize transformed data feeding a chart (`useMemo`) — do not recompute derived series on
  every render.
- Lazy-load heavy chart code (visx compositions, large Recharts trees) per route.
- Wrap charts in a fixed-aspect-ratio container so the layout does not shift while data loads.
- Virtualize or aggregate very large series (thousands of points) before handing them to the
  chart — render what's visible/meaningful, not the raw row count.
