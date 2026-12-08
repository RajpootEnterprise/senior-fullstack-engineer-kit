# 03. Frontend — React & TypeScript

## Daily Engineering Patterns
- **Debounce Search Inputs:** Prevent firing an API request on every keystroke.
- **Code Splitting:** Use `React.lazy` + `Suspense` for route-level bundles.
- **Strict TypeScript:** Enable `strict: true` and prefer discriminated unions for async state (`loading | success | error`).
- **Avoid Unnecessary Re-renders:** Keep state as local as possible before reaching for `useMemo` / `useCallback`.

## Included Code
- [`useDebounce.ts`](./useDebounce.ts) — Reusable TypeScript hook for debouncing values.