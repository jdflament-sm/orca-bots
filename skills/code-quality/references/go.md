# Go

Sources: [Go Code Review Comments](https://go.dev/wiki/CodeReviewComments) (CRC) and [Effective Go](https://go.dev/doc/effective_go) (EG).

## Errors

- Never discard an error with `_`; check it. CRC: Handle Errors. EG: "Always check error returns; they're provided for a reason."
- No `panic` for normal error handling; return an `error`. CRC: Don't Panic.
- Error strings are lower case, no trailing punctuation. CRC: Error Strings.
- Keep the happy path at minimal indentation; handle the error first and return. CRC: Indent Error Flow.
- A non-nil error is logged at Error level, once, where it is handled (see `SKILL.md`).

## Design

- Interfaces belong in the package that uses them, not the one that implements them; keep them small. CRC: Interfaces.
- No meaningless package names (`util`, `common`, `misc`, `api`, `types`, `interfaces`). CRC: Package Names.
- Do not name result parameters just to avoid declaring a variable; naked returns only in a handful of lines. CRC: Named Result Parameters, Naked Returns.
- Do not pass pointers just to save bytes. CRC: Pass Values.
- Receiver names are short and consistent, never `me`, `this` or `self`. CRC: Receiver Names.
- Exported names and non-trivial unexported ones have doc comments (this is the one place comments are expected; they say what, not why-not). CRC: Doc Comments.
- Names say what the thing is; no `data`, `handle`, `load`. EG: Names.

## Concurrency

- A function using a `context.Context` takes it as the first parameter. CRC: Contexts.
- When you start a goroutine, make clear when or whether it exits. CRC: Goroutine Lifetimes.
- Prefer synchronous functions; let the caller add concurrency. CRC: Synchronous Functions.

## Layering

- Follow the repo's service and repository layering and its proto contracts: handler validates and calls one service; the service holds business rules; the repository builds the query in one method.
- Dual-shape responses are normalised in the server, once, not adapted in each client.
- Schema changes go to the migrations repo first; the Go model follows by hand (`sql.md`).
