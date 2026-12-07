---
name: code-quality
description: >-
  Load before writing or reviewing code. What good code is: workers apply it
  when writing and the reviewer when reviewing, so both use one standard. Language-agnostic principles here;
  per-language rules in references/, loaded only for languages in the diff.
---

# Code quality

Repo conventions decide where files live and what things are called. They do not decide design: do not copy bad design because it exists nearby. Leave untouched code alone.

## Principles

1. One job per module, function and component. A unit that fetches and computes, or computes and renders, gets split. [SOLID: single responsibility](https://en.wikipedia.org/wiki/SOLID)
2. Depend on abstractions at layer boundaries, and keep imports one-way: entry points call services, services call repositories, nothing imports upward. [SOLID: dependency inversion](https://en.wikipedia.org/wiki/SOLID)
3. Extend by adding, not by editing a switch: new behaviour is a new part, not a new flag on an old one. [SOLID: open-closed](https://en.wikipedia.org/wiki/SOLID)
4. A design pattern only when the problem in front of you calls for it. No factory, registry, config map or "mode" the domain does not already name.
5. Validate at the edge (controller, handler, route) and pass typed values inward. No parsing or branching in controllers; one service call per request.
6. Names are verb-noun and say what is returned (`getTicketsOfWeek`, not `data`, `rows`, `load`, `handle`). Same verb family as neighbours. Components and modules are named for what they are, not the tech behind them. [Effective Go: names](https://go.dev/doc/effective_go)
7. Derive values from objects already in scope. Never pass `isPerson` next to `person`.
8. Errors: every failure is handled or returned with its cause; never swallowed, never a broad catch that hides it. [Effective Go: errors](https://go.dev/doc/effective_go)
9. Logging levels, one meaning each. Error: any exception or non-nil error. Warn: exceptional non-error state (orphaned record, unexpected request shape, parse issue). Info: service state only (start, stop, consumer change). Debug: detail for a live issue. Never trace. Never log secrets.
10. Minimal diff, scoped to the task. No "while I'm here", no refactor of code the task does not touch. A small fix related to the PR in progress goes into that PR.
11. No explanatory comments: if code needs a paragraph, rewrite the code. No ticket numbers in comments.
12. No slop: no dead code, no speculative options, no stacked wrappers, no type escapes to silence a checker, no `setTimeout` resets, no ref mirrors of state.
13. Tests: unit tests for pure logic; a bug fix has a test that fails without the fix when the repo tests that layer. Every behaviour, performance or refactor change ships with tests that prove no regression: one case per branch and edge case that decides the result, and for a rewrite of existing logic an equivalence test comparing old and new on the same inputs. No PR reaches the owner while a case that decides the result is untested; speed or staging checks never replace tests.
14. Code that moves keeps its validation and error handling.
15. Contracts: an API, event or schema change stays backward compatible while old callers exist; breaking changes ship in steps (add, migrate callers, remove). A response that exists in two shapes is normalised once on the server, not adapted in each client.
16. Security at the boundary: validate and bound all input, check authorization where the data is read, no secrets in code or logs, no data leaving the system that was not meant to.
17. Performance by evidence: no N+1 queries, unbounded loops or result sets, repeated network calls or work in hot paths; when unsure, name the measurement instead of guessing.
18. Concurrency: every goroutine, timer, listener or subscription has an owner that ends it.
19. A claim like "best practice" needs a source you opened; otherwise say it is a house rule.

## Pick references

Load only the ones for languages in the diff. If the repo has its own rule on the same point, the repo wins on conventions, these win on design.

- `references/typescript.md`: `.ts`, `.tsx`
- `references/react.md`: components, hooks, JSX
- `references/go.md`: `.go`
- `references/yaml-k8s.md`: manifests, Helm, Kustomize, CI config
- `references/sql.md`: schema, migrations, queries

## Reviewing with it

Each finding names the principle or reference line it breaks. A rule with no line here is a nit at most.
