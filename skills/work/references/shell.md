# Shell hygiene

Every item avoids a permission prompt that stops you and makes the owner click.

- One plain command per call. No `&&` or `;` chains, no `cd` (use `git -C <dir>`), no shell variables, `$(...)` or brace expansion: write the literal paths.
- Create and edit files with your file tools, not `sed -i`, `python -c` or heredocs.
- Read web pages with your fetch tool, not `curl`.
- Never touch `.env*`, registry or token files. Never copy a repo into a temp folder. Never print tokens.
- One dev server, started in the background on the port the brief names, and reused. No `sleep` loops. Stop only a server you started, by its own PID; never `pkill` by name.
- Before a long chain of docker or delete checks that would each prompt, ask the coordinator to pre-allow them.
- If a command still prompts, do not retry variants: rephrase it as a plain call or ask the coordinator.
- A handoff or question always gets an answer, even "blocked: <why>".
- Before saying a component or API does not exist, check the installed or published package.
