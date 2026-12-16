# PR review

Review the teammates' PRs that wait on the owner. The automation's prompt gives its precheck command and the coordinator's address. Reviewed heads are in `${ORCA_BOTS_STATE:-$HOME/.local/state/orca-bots}/pr-reviewed.txt`, one `<repo>#<n>@<head sha>` per line.

1. Run the precheck command: each `<repo>#<n>@<head sha>` it prints is a PR to review. Then search the review-request channel named in `OWNER.md` (Who can ask) over the last 7 days: a message not from the owner that links a PR and mentions the owner or their team adds that PR when it is open, not a draft, not the owner's, not in a repo the command skips, and not in the state file at its current head. Keep the message link. Nothing to review: end with NO_REPLY.
2. The same PR in the state file at an older sha is a re-review: read only what changed since that sha and whether the earlier comments were answered.
3. Per PR, load `review` and `jd-sm-skills:code-quality`. Read code with `gh`, or `git show` on a fetched PR ref; never check out, branch or edit in the owner's checkouts. Plain read-only commands only: one that prompts stalls the run. If your agent has a built-in code review command, run it at high effort on the PR URL to find candidates; it posts and fixes nothing. Read the ticket the PR names (tracker in `OWNER.md`).
4. A finding you cannot prove becomes a short question or is dropped. Another reviewer's approval does not change your verdict.
5. Load `voice`, then write the review body and each comment on its `path:line` at the head, in the review style of `OWNER.md` (Voice).
6. GitHub event, posted now without asking: `fix first` or questions = comment review with at least one comment (never request changes); nothing to comment = approve with the body only.
   One review per PR: body and inline comments in a single `addPullRequestReview` GraphQL mutation (pullRequestId, commitOID = head sha, event, body, threads with path, line, side RIGHT) that returns the review URL and its comment URLs, written to a file and sent with `gh api graphql -F query=@<file>`; no `-X`, `--method` or `--input`. A comment on a line outside the diff goes in the body with its `path:line`.
7. Append every PR you reviewed to the state file as `<repo>#<n>@<head sha>`, approvals included.
8. Final message, per PR: links (PR, chat message, ticket, review), verdict, each kept finding with `path:line`, each dropped one with a one-line reason. Send nothing to the coordinator.
