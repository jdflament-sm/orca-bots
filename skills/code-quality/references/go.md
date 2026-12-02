# Go

- Follow the repo's service and repository layering and its proto contracts. Normalise dual-shape responses here, not in the web client.
- Check every returned error; never discard one with `_` without a reason on the line. [Effective Go: errors](https://go.dev/doc/effective_go)
- Error strings are lower case and carry no trailing punctuation. [Go Code Review Comments: error strings](https://go.dev/wiki/CodeReviewComments)
- A function that uses a `context.Context` takes it as the first parameter. [Go Code Review Comments: contexts](https://go.dev/wiki/CodeReviewComments)
- Names say what the thing is; short in small scopes, descriptive when exported. No `data`, `handle`, `load`. [Effective Go: names](https://go.dev/doc/effective_go)
- Interfaces are satisfied implicitly: define them where they are used, small, not next to the implementation. [Effective Go: interfaces](https://go.dev/doc/effective_go)
- Logging: non-nil error is Error level; see `SKILL.md` for the other levels.
- A change to a database schema goes to the migrations repo first; the Go model follows by hand (`sql.md`).
