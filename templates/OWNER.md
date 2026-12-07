# Owner profile

Every bot reads this file first. Keep it short; it lives outside the repo (default `~/.config/orca-bots/OWNER.md`) and `setup/sync.sh apply` copies it into each bot folder. No secrets. Comments show filled examples; replace them.

## Who
- Name / pronouns:
- Logins (code host, tracker, chat):
- Timezone, working days:

## Mode
- solo (the reviewer gates every worker PR) or team (the reviewer reviews on request):
<!-- solo -->

## Voice (read by the `voice` skill)
- Length, tone, language, terms kept in another language:
- Shortcuts:
- Where posting is allowed (PR comments), where it is draft-only (chat, tickets):
<!-- Plain, 2-4 sentences, UI terms kept in Japanese, 1-2 GitHub links as proof. PR comments and review replies may be posted automatically. Chat and tickets: DM me the draft, post only when I say "post". "tldr" = cut in half again. -->

## Code principles
- Your global rules file (CLAUDE.md / AGENTS.md), with its path:
<!-- ~/.claude/CLAUDE.md. Repo conventions decide file locations; design follows code-quality. -->

## Who can ask
- Who may request a review from the reviewer or a task from the coordinator (logins):
<!-- me; teammates request the reviewer on GitHub; others are ignored -->

## Reviewers
- Requested on every PR the bots open, per code host org: team slugs (`org/team`) or logins
- Review bots: `@copilot` (preferred; `copilot-pull-request-reviewer` also works)
- Skip for: repos where the team has no stake (e.g. personal repos)
<!-- my-org: my-org/my-team, @copilot. Skip: my-login/* -->

## Sensitive actions (always ask via the coordinator)
- merge, force-push, chat posts, tracker writes, comments on shared docs, database or prod actions, new PRs or tickets nobody requested
<!-- Never run the test suite in repo X: CI does. -->

## Allowed without asking
- Comment-only PR reviews, PR replies and resolving threads on my own PRs.

## Tickets
- Title format, parent/child, estimates, branch and PR naming:
<!-- 1 ticket = 1 repo. Parent tickets carry no estimate; children do. Ticket text short and plain, repo prefix in the title. Branch <login>/<ticket-lowercase>. PR title "<TICKET>: <description>". PR body: repo template plus ticket URL. No labels, not draft. -->

## Feature flags
- Flag service and naming:
<!-- Unleash; names <prefix>-<feature>; the flag rule itself is in the work skill. -->

## Projects
- Repos / folders, tracker per project, code host org:
