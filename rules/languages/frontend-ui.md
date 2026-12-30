---
name: frontend-ui
description: Modern frontend UI standards for React 19, Vue 3, semantic HTML, WCAG 2.2 AA accessibility, Core Web Vitals, and state separation.
category: languages
globs:
  - "**/*.tsx"
  - "**/*.jsx"
  - "**/*.vue"
  - "**/*.svelte"
  - "**/*.css"
  - "**/*.scss"
  - "**/*.html"
alwaysApply: false
tags: [frontend, react, vue, accessibility, performance]
---

# Frontend & UI Engineering

Build accessible, responsive, high-performance interfaces using semantic HTML first, modern component frameworks (React 19 / Vue 3 Composition API / Svelte), and disciplined state management.

## Semantic HTML & Accessibility (WCAG 2.2 AA)

- **Native HTML before ARIA.** Use `<button>`, `<a href>`, `<dialog>`, `<nav>`, `<main>`, `<label>`, `<fieldset>` before reaching for `role` attributes.
- Ensure every interactive control is keyboard-operable (`Tab`, `Enter`, `Space`, `Escape` to dismiss overlays) with visible `:focus-visible` outlines. Never remove focus outlines without an accessible replacement.
- Manage focus explicitly when opening/closing modals, drawers, or route transitions, and announce dynamic async updates with `aria-live="polite"`.
- Maintain color contrast >= 4.5:1 (normal text) and >= 3:1 (large text, UI components, focus rings), and target >= 24x24px minimum pointer hit areas (44x44px preferred on touch).
- Always provide meaningful `alt` text on informative images and `alt=""` on decorative ones.

## Component & State Architecture

- Keep components small, cohesive, and single-purpose. Separate data fetching/orchestration from pure presentational components.
- **Server state vs. client state:** Use dedicated query caches (TanStack Query, SWR, Apollo, Pinia Colada) for remote data instead of mirroring API responses into manual `useEffect` + `useState` / global stores.
- **React 19:** Functional components and hooks only. Compute derived values directly during render — do **not** use `useEffect` to sync props or derive state. Only use `useEffect` to synchronize with external systems (subscriptions, timers, DOM APIs) and always return a cleanup function.
- **Vue 3:** Use `<script setup lang="ts">`, Composition API composables, and Pinia for shared client state (avoid legacy Options API/Vuex for new code).
- Handle all UI states explicitly: loading (skeleton/spinner without layout jump), empty, error (with recovery action), and success.

## Core Web Vitals & Styling

- **LCP:** Preload/prioritize the hero image (`fetchpriority="high"`), avoid lazy-loading above-the-fold images, and minimize render-blocking CSS/JS.
- **INP:** Keep event handlers fast, defer expensive filtering/rendering (`useTransition`, debouncing, web workers), and virtualize large lists.
- **CLS:** Always set explicit `width`/`height` or `aspect-ratio` on images, videos, embeds, and skeletons so content never jumps on load.
- Follow the repo's styling system (Tailwind, CSS Modules, CSS variables/tokens). Avoid inline styles except truly dynamic runtime values (e.g., CSS custom property coordinates). Use logical CSS properties (`margin-inline`, `padding-block`) for internationalization readiness.
- Sanitize any untrusted HTML strictly (prefer framework auto-escaping; never pass user input to `dangerouslySetInnerHTML` or `v-html`).

## Testing

- Use **Testing Library** (React/Vue) querying by accessible role, label, or visible text (`getByRole`, `getByLabelText`) — avoid brittle CSS selector or `data-testid` queries when semantic queries work.
- Test user flows (keyboard + pointer interactions, validation errors, loading/error states) and include **Playwright** E2E + automated accessibility checks (`@axe-core/playwright`) for critical journeys.

## Anti-Patterns to Avoid

- `<div onClick={...}>` or clickable `<span>` instead of semantic `<button>` / `<a>`.
- Synchronizing derived state with `useEffect` + `setState` (causes extra renders and stale state bugs).
- Using array index as React/Vue `key` for dynamic, reorderable, or filterable lists.
- Fetching inside effects without cancellation (`AbortController`) or race-condition protection.
- Blindly sprinkling `useMemo`/`useCallback`/`React.memo` everywhere without a measured render bottleneck (especially with React Compiler).

## Verification

1. Run linter, formatter, and type-check (`tsc --noEmit` / `vue-tsc`).
2. Run component/unit tests covering interactions, error, and empty states.
3. Verify keyboard-only navigation, focus ring visibility, and responsive layout (mobile + desktop).
4. Run Playwright/a11y checks for critical UI flows when available.
