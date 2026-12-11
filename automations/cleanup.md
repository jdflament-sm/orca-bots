# Cleanup

Close terminals nobody uses and remove Orca worktrees whose work has shipped. When unsure, keep it and list it.

Only two commands may change anything: `orca terminal close --terminal <handle>` and `orca worktree rm --worktree path:<path> --json`, never with `--force` or `--delete-branch`. Nothing else that writes: no rm, push, stash, prune or branch delete.

1. Terminals (`orca terminal list --json`). Close one only when all hold: no live worker in its workspace (`orca orchestration worker-list --json`, match on the workspace path; any terminal state other than `released` is live), no agent mid-turn, `lastOutputAt` older than 6 hours, nothing typed at its prompt (`orca terminal read --terminal <handle> --screen` when unsure). Never your own session or a bot chat.
2. Worktrees (`orca worktree list --json`, only rows with `isMainWorktree: false` under the Orca workspaces folder, never a repo checkout). Keep one with uncommitted changes (`git -C <path> status --short`), a detached HEAD, the default branch, a live worker (as in step 1) or a terminal still open. Find its PRs from inside the worktree, so the repo comes from its remote: `(cd <path> && gh pr list --head <branch> --state all --json number,state,url)`. Remove it when a PR is MERGED or CLOSED and none is OPEN, or when it has no PR, its last commit is older than 14 days and HEAD equals `origin/<branch>`.
3. List only, change nothing: git worktrees Orca does not list (`git -C <main checkout> worktree list`), stale ones (`git -C <main checkout> worktree prune --dry-run`), empty folders next to the worktrees.
4. Final message, nothing else: closed terminals (title, idle time), removed worktrees (path, branch, PR link and state), kept candidates with the reason, the list-only items. Never quote a secret seen on a screen: say where it is. Nothing closed or removed and nothing for the owner to decide: end with NO_REPLY.
