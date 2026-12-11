# Contributions page

Refresh the owner's contributions page. `OWNER.md`, section "Contributions page", names the page, the period start, the window anchor, the reader and the metrics with their sources. That page is the only thing you may edit; everything else is read-only.

1. Fetch the page and note its Period end date (the last refresh).
2. Recount every metric from the period start to today, each from its source, queried in this run. Search results are capped (`gh search`: 1000), so count in date-range chunks. Reviews exclude the owner's own PRs. Story points count leaf tickets only, never a parent and its child. Read the description of notable new PRs for before/after numbers. Reading and searching may go to subagents on a cheaper model; what goes on the page and its wording stay with you.
3. Load `voice`, then make the smallest edits (targeted replacements, never a full-page rewrite): Period end date, key numbers, new items in the section they belong to, one line per finished window in the per-window section, Highlights only when something bigger happened. On this page you may replace an old number and drop the oldest lines of a section that passes about 10 bullets. Page tone wins over `voice` defaults: short lines, results and numbers, no justification, no implementation detail, no ticket or PR numbers unless needed, never a grade or level.
4. A source that fails: keep the old number and say so. Nothing invented: no claim about trust, impact or goals without a source read in this run.
5. Final message, nothing else: the page link, each number that changed (old → new), sources that failed, and what you left out because it could not be verified.
