---
name: react
description: Use when building React UI for a Route C premium data product — components, hooks, server state, and the generated API client, on a Vite + TypeScript + Tailwind + TanStack Query stack. Independent of a specific meta-framework; see the nextjs skill if SSR/SEO is required.
---

# React Skill

## Rules

- keep components small and composable
- avoid overly coupled state
- document main screens and flows when relevant

## Stack (Route C)

- Vite + React + TypeScript as the base — not Next.js unless SSR/SEO is required (that's the
  nextjs skill's domain).
- Tailwind consuming the design-system tokens (see the design-system skill) — never hardcode
  styles; if a value isn't a token, it doesn't belong in a component.
- TanStack Query for server state: fetching, caching, and loading/error states.
- A **typed API client generated** from `api-contract/openapi.yaml` (see the api-design skill) —
  never hand-write fetch types that can drift from the contract.
- Charts via the charts skill (visx for the hero piece, Recharts for standard charts).
- Motion via the design-system skill's `motion.ts` presets — no ad hoc animate objects.

## Structure

- feature-based folders; separate presentational components from data hooks
- co-locate a component's loading/empty/error states with it (design-system requires all three)
- keep the generated API client in a dedicated folder; never edit it by hand — regenerate from
  the contract when it changes

## State

- server state → TanStack Query; local UI state → React state/hooks
- do not put server data in global stores "just in case" — TanStack Query's cache is the source
  of truth for anything that came from the API
