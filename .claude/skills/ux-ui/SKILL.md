---
name: ux-ui
description: Use when making UX/UI or visual design decisions — layout, usability, information hierarchy, or styling for web interfaces. Covers three delivery routes: formal web app (A), analytical pilot (B), and premium data product (C).
---

# UX/UI Skill

## Choosing a route

| Intent | Route |
|---|---|
| Formal web application — CRUD, forms, internal tools | A |
| Analytical hypothesis validation — internal dashboards, pilots | B |
| Dashboard IS the product — client-facing, demos, webinars, unique design | C |

## Route A — Formal web app

Philosophy: usability first, polish second.

- clarity over decoration; make hierarchy obvious
- reusable components; separate layout, components, and page logic
- consistent forms, tables, cards, filters, and states
- keep the primary action obvious; use progressive disclosure for complex flows
- prefer simple navigation structures
- prefer Tailwind for styling; avoid ad hoc one-off rules
- maintain readable color contrast; keep spacing and typography consistent
- design for usefulness first; visual polish is deferred

## Route B — Analytical pilot (Streamlit)

Philosophy: readable and fast to build, polish second.

- prefer simple, readable Streamlit layouts
- reduce clutter on dashboards; keep KPIs, filters, charts, and tables scannable
- use Plotly for interactive visualizations when appropriate
- do not turn an analytical pilot into a pseudo-enterprise frontend too early
- stop building when the hypothesis can be validated; over-engineering is waste

## Route C — Premium data product

Philosophy: visual design and motion are core value, not decoration. This route **inverts** the polish-second rule — the dashboard IS the product.

- distinctive, non-template visual identity driven by a design system (see the design-system skill)
- purposeful animation and transitions (see the design-system skill motion guidance)
- one "hero" visualization per view (see the charts skill); everything else sober
- data integrity first: animation serves the data, never obscures it
- animated-UI guardrails (non-negotiable):
  - respect `prefers-reduced-motion`
  - animate only `transform` and `opacity`; keep a 60 fps budget
  - AA contrast on all text and data marks
  - never encode series by color alone; pair with shape, label, or pattern
  - provide a tabular alternative per chart
  - manage focus correctly across view transitions
- use Route C **only** when the dashboard is a deliverable; not for internal hypothesis validation (that is Route B)

## Output expectations

When working on UI-related tasks:

- state which route applies and why
- explain key UX decisions briefly
- identify the main screens or views
- call out important layout or navigation assumptions
- keep design choices aligned to MVP scope (Routes A/B) or design-system scope (Route C)
