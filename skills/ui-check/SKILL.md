---
name: ui-check
description: >-
  Check a user-facing change in a real browser: walk the flow as a user, take
  screenshots, run one design pass per PR. The project's design system stays
  the authority.
---

# UI check

The owner judges UI by running it. So do you, before reporting.

- Start the app with the brief's run command or preview URL, on the port the brief names.
- Walk the changed flow end to end as a user: does it do what the PR claims? Note console errors.
- Check every language the product ships and desktop and phone widths. Run an overlap and overflow scan on a production build (390, 768, 1440 px) and read its screenshots; say what it does not cover (size, colour, states).
- Check states the change touches: default, hover, focus, disabled, loading (first load and every page, filter or sort change, on a throttled network), empty, error. Keyboard path and visible focus.
- Judge affordances, not only errors: where each control goes (inside the app or external), what a click does before you click, hierarchy and density, no repeated context in titles, familiar patterns over invented ones.
- Hierarchy: controls take design-system variants by importance; real actions look like actions; popover triggers are quieter. One badge per row at most, for what matters; the rest is plain text.
- Hierarchy: text follows the page structure. Each level uses its own heading tag (h1 page, h2 section, h3 group) and the design system text style for that level; content is never bigger than its heading; the same role uses the same tag and style on every screen. Check every text element on each changed screen, not only the ones in the plan.
- Charts use the design system's colours, never multicolour.
- Screenshot each state that proves the change; attach to the PR and refresh after each push.

## Design pass: one per PR

If an impeccable-style design skill is installed, run its critique and audit once on the changed screen, after the worker is done. Not on every iteration. Without one, check spacing, alignment, type, colour tokens, icons and copy by eye.

The project's design system is the authority. A suggestion that conflicts with it is a nit at most; never change tokens, fonts or components it defines. If the design tool's launcher fails, do not retry.

## Output

- `selector or state: expected vs actual: smallest fix`, ranked blocker / warning / nit, 5 bullets at most. No "ship" while a demanding product manager would still notice something.
- Report only; a worker applies fixes.
