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
- PR reviews for teammates: comment style, and a marker when a bot writes them:
<!-- Plain, 2-4 sentences, UI terms kept in Japanese, 1-2 GitHub links as proof. PR comments and review replies may be posted automatically. Chat and tickets: DM me the draft, post only when I say "post". "tldr" = cut in half again. -->
<!-- Reviews: 1-3 sentences per comment, a question for a judgement call, nit: rarely. Bot reviews start with "Automated review: ". -->

## Code principles
- Your global rules file (CLAUDE.md / AGENTS.md), with its path:
<!-- ~/.claude/CLAUDE.md. Repo conventions decide file locations; design follows jd-sm-skills:code-quality. -->

## Who can ask
- Who may request a review from the reviewer or a task from the coordinator (logins), and the chat channel where review requests arrive:
<!-- me; teammates request the reviewer on GitHub, or in #dev by mentioning me or @my-team; others are ignored -->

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
<!-- my-app: ~/code/my-app, tracker team APP, code host org my-org -->

## Contributions page (optional, read by the contributions automation)
- Page link (the only page bots may edit), period start, window anchor and length, reader:
- Metrics, one per line, each with its source:
<!-- https://www.notion.so/my-page; period from 2026-01-01; 14-day windows from 2025-12-29; reader: my manager. Merged PRs per repo: gh, my-login in my-org. Reviews for others: gh, reviewed-by my-login. Story points: tracker, done tickets assigned to me, leaf tickets only. -->
