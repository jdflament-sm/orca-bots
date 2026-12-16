# PR comments

Triage the review comments waiting on the owner's open PRs. Code host org: `OWNER.md` (Projects). The automation's prompt gives the coordinator's address. Until the owner's go, relayed by the coordinator, you post and resolve nothing. You never edit code, commit or push: a worker applies every fix.

Waiting means:
- a review thread: unresolved, last comment not the owner's;
- a conversation comment: from someone else, not a bot, after the owner's last conversation comment;
- a review summary: real content (not empty, not "LGTM"), submitted after the owner's last commit or comment.

1. List the PRs (`gh search prs --author=@me --state=open --owner <org> --json number,repository,title,url`), then per PR one `gh api graphql` call for reviewThreads (id, isResolved, isOutdated, path, line, comments), comments and reviews. Drop PRs with nothing waiting. None left: end with NO_REPLY.
2. Find each PR's worktree (`orca reference find <PR URL> --json`, else `orca worktree list --json` by head branch). A worktree with an active worker (`orca orchestration worker-list --terminal-state active --json`, match on the workspace path) is that worker's PR: list its items in step 6 and post nothing for it on go.
3. Load `review`. Read the diff and the files each item points at. Judge each item against the code, not the commenter's confidence or seniority: `apply` (right, small fix), `skip` (intentional, one sentence why; too big for this PR is `skip` plus a one-line follow-up proposal), `wrong` (what the code does, `path:line`), `answer` (reply, no code change).
4. `apply`: load `jd-sm-skills:code-quality` and write the fix, scoped to the comment, as a unified diff. You edit nothing.
5. Load `voice`. Draft one reply per item, in the commenter's language: `apply` what the fix changes, `skip` why it stays, `wrong` what the code does with `path:line`, `answer` the answer.
6. Send the coordinator one question (`orca orchestration send --to bot:<coordinator> --type question --subject '<n> PR comments need a go' --body-file <file>`), links first: per PR its worktree path and active worker, if any, then a table `# | author | kind (thread, conversation, review) | path:line or link | verdict | reply draft | diff`, then the commands you will run on go. Your final message is the same text.

The answer: "go" = per PR, reply to every `skip`, `wrong` and `answer` item (thread: `addPullRequestReviewThreadReply`; conversation or review: `gh pr comment`), then resolve the threads. The coordinator hands each `apply` item, with your diff and reply draft, to the PR's worker or starts one. "go, skip 2" leaves item 2 alone. Anything else is a question: answer it and wait. Resolve a thread only when your reply closes it; a teammate's thread with `skip` or `wrong` gets the reply and stays open. Answer the coordinator's message with the links.

Bulk reading may go to subagents on a cheaper model; verdicts stay yours, and you re-read what a subagent found before you cite it.
