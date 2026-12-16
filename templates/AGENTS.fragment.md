# Project convention fragment

Optional. Copy only the marked block into a project's `AGENTS.md` or `CLAUDE.md`, and only with the owner's go. Keep everything outside the markers verbatim.

```md
<!-- orca-bots:begin -->
## Agent conventions

- Load `work` and `jd-sm-skills:code-quality` before changing code; `review` before reviewing.
- Never overwrite text or code. Use additive edits and marker blocks.
- Work in a worktree; open a PR; merge only through review and CI. No direct pushes to the default branch.
- Answers: 2-4 sentences, 5 bullets at most, cite file:line.
- Local project rules outside this block are the owner's and are never changed by bots.
<!-- orca-bots:end -->
```
