/**
 * Motion presets — Route C premium data product.
 *
 * Uses Motion (`motion/react`). Import presets instead of writing inline animate
 * objects: ad hoc timing drifts between views, presets keep it coherent.
 *
 * Two rules these presets encode:
 *   1. Only `transform` (x/y/scale) and `opacity` are animated. Never width, height,
 *      top/left, box-shadow, or filter — those cost layout or paint.
 *   2. Durations mirror the CSS motion tokens in `tokens.css` (fast/base/slow).
 *
 * ALWAYS gate with useReducedMotion — see `reduced` at the bottom of this file.
 */

import type { Transition, Variants } from "motion/react";

/** Mirrors --duration-* in tokens.css, in seconds. */
export const duration = {
  fast: 0.12,
  base: 0.22,
  slow: 0.4,
} as const;

/** Mirrors --ease-* in tokens.css. */
export const easing = {
  standard: [0.4, 0, 0.2, 1],
  entrance: [0.16, 1, 0.3, 1],
  exit: [0.4, 0, 1, 1],
} as const;

export const transition: Transition = {
  duration: duration.base,
  ease: easing.entrance,
};

/** Default entrance for cards, panels, and section content. */
export const fadeInUp: Variants = {
  hidden: { opacity: 0, y: 12 },
  visible: { opacity: 1, y: 0, transition },
  exit: {
    opacity: 0,
    y: -8,
    transition: { duration: duration.fast, ease: easing.exit },
  },
};

/** For elements that should feel like they land rather than slide — modals, hero charts. */
export const scaleIn: Variants = {
  hidden: { opacity: 0, scale: 0.96 },
  visible: { opacity: 1, scale: 1, transition },
  exit: {
    opacity: 0,
    scale: 0.98,
    transition: { duration: duration.fast, ease: easing.exit },
  },
};

/**
 * Parent for KPI rows and card grids. Pair with `staggerItem` on children.
 *
 * Keep the whole sequence under ~400ms: with more than ~6 children, lower
 * staggerChildren rather than letting the tail run long.
 */
export const staggerContainer: Variants = {
  hidden: { opacity: 0 },
  visible: {
    opacity: 1,
    transition: { staggerChildren: 0.05, delayChildren: 0.04 },
  },
};

export const staggerItem: Variants = fadeInUp;

/**
 * Reduced-motion variants: a cut, not a slower animation.
 *
 * Usage — pick the variant set at render time, never conditionally call the hook:
 *
 *   const prefersReduced = useReducedMotion();
 *   <m.div variants={prefersReduced ? reduced : fadeInUp}
 *          initial="hidden" animate="visible" exit="exit" />
 *
 * Also wrap the app in <LazyMotion features={domAnimation}> and use `m` rather than
 * `motion` to keep the animation runtime out of the initial bundle.
 */
export const reduced: Variants = {
  hidden: { opacity: 0 },
  visible: { opacity: 1, transition: { duration: 0 } },
  exit: { opacity: 0, transition: { duration: 0 } },
};
