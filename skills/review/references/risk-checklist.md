# Risk checklist

Use the rows that match what the diff touches. Each hit is a finding with `file:line`.

| Touches | Check |
| --- | --- |
| Schema, migration | Everything in `jd-sm-skills:code-quality` sql reference |
| Auth, permissions | The check sits where the data is read, not only in the UI; default deny; re-read the entry point on every new head |
| API, events, proto | Contracts rule in `jd-sm-skills:code-quality`; callers in other repos listed |
| Dependency bump | Changelog read; major bump is a sensitive action; lockfile diff matches |
| Infra, manifests | Diffed against a production app; "what CI cannot prove" listed in the PR (`jd-sm-skills:code-quality` yaml-k8s reference) |
| Feature flag | Flagged or ships dark, stated; follows the flag rule in `work` |
| Concurrency, retries | Owner for each goroutine, timer, subscription; idempotent retries; timeouts set |
| Errors, logging | Failures returned or logged once at the right level; no secrets in logs |
| UI | `ui-check` run; screenshots current for the head |
| Tests | The tests `jd-sm-skills:code-quality` requires exist and would fail without the change |
