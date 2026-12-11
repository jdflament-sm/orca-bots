# React

A component is simple and reusable, or it does not exist. The parent decides what to render by placing children, not by passing props the child has to interpret. Feature markup used once stays inline in the page.

## Composition

- Favour composition: split responsibility across cooperating parts. [components.build: Composition](https://www.components.build/composition) · [Core principles](https://www.components.build/principles)
- Parts are named exports of one file (`Root`, `Item`, `Trigger`, `Content`, `Title`, `Description`). [components.build: Composition](https://www.components.build/composition)
- Every part extends the props of the element it wraps (`ComponentProps<"div">`), spreads them last, and exports its props type as `<Name>Props`. [components.build: Types](https://www.components.build/types)
- Merge className with `cn()`: `className={cn("default", props.className)}`. [components.build: Types](https://www.components.build/types) · `cn` helper: [shadcn/ui manual install](https://ui.shadcn.com/docs/installation/manual)
- Polymorphic parts use `asChild` with a slot, not an invented `as` or `kind` prop. [components.build: As child](https://www.components.build/as-child) · [Polymorphism](https://www.components.build/polymorphism)
- `cva` only for visual variants (size, tone), never for behaviour or content. [components.build: Polymorphism](https://www.components.build/polymorphism)
- UI work starts from the project's design system, the existing components and the page patterns already in the repo. A mock or sketch shows what facts to display, never how.
- Follow the shadcn/ui shape for house components: [shadcn/ui components](https://ui.shadcn.com/docs/components). Where the project has a design system, use its component before building one, and use one text style per role (title, id, meta, status, age) across row types.

## Props

- No prop carries words or builds words: no `label`, `*Label`, `labels`, `get*Label`, `copy`, `text`. Words arrive as `children`, placed by the parent.
- No `context` prop. Pass the plain data the component shows, nothing else; never pass team, language or rotation so a component fetches or derives for itself.
- No boolean or mode props that switch layout or behaviour (`compact`, `kind`, `isX`). Two jobs, two components.
- No callbacks that only build text or close something, and no ref or callback props that patch behaviour (focus, open state). The parent places the trigger so the library handles it.
- A component owns its look, never what goes inside it.
- Server pages own the words: read the i18n bundle once at the page and write every visible string into children. Leaf components never import i18n.
- Client code only at the interactive leaf. No context wrapper around a big tree, no hidden copy rendered per item.

## State and effects

- No `useEffect` to sync state. Compute from props or state during render. [react.dev: You might not need an Effect](https://react.dev/learn/you-might-not-need-an-effect)
- Components are pure: same props and state, same output; no mutation of props or of state objects, no work in render that has side effects. [react.dev: Keeping components pure](https://react.dev/learn/keeping-components-pure) · [Updating objects in state](https://react.dev/learn/updating-objects-in-state)
- List keys come from the data and are stable; never generate them while rendering. [react.dev: Rendering lists](https://react.dev/learn/rendering-lists)
- No `useRef` mirror of state, no `setTimeout` reset. Keep minimal state and decide where it lives. [react.dev: Thinking in React](https://react.dev/learn/thinking-in-react)
- A hook exists only when it is small, generic and reused (`useLocalStorage`, `useInterval`). Feature logic stays inline in its component. Providers full of effects are banned; providers never own dialogs.
- A paged or filtered list shows a loading state on every page or filter change, not only the first load. With `placeholderData: keepPreviousData`, `isLoading` stays false after the first page: keep the previous rows and show a non-blocking loader (dim the rows or a spinner by the pager) while `isPlaceholderData`. [TanStack Query: Paginated queries](https://tanstack.com/query/latest/docs/framework/react/guides/paginated-queries)
- Parsing and grouping are pure functions in `lib/` with unit tests; components stay thin.

## Self-check before pushing

`git grep -nE "(labels|Labels|Label|context)\??:" -- components` and `git grep -n "i18n" -- components` must print nothing (adapt the folder name to the repo). Paste the output in the report.
