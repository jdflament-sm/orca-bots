# Risk checklist

Use the rows that match what the diff touches. Each hit is a finding with `file:line`.

| Touches | Check |
| --- | --- |
| Schema, migration | Safe while old code runs; deploy order migrations, servers, web; large-table locks; models updated by hand (`code-quality/references/sql.md`) |
| Auth, permissions | The check sits where the data is read, not only in the UI; default deny; re-read the entry point on every new head |
| API, events, proto | Backward compatible; dual shapes normalised once on the server; callers in other repos listed |
| Dependency bump | Changelog read; major bump is a sensitive action; lockfile diff matches |
| Infra, manifests | Diffed against a production app; "what CI cannot prove" listed in the PR (`code-quality/references/yaml-k8s.md`) |
| Feature flag | Flagged or ships dark, stated; flag-off path unchanged; gated once at the entry point |
| Concurrency, retries | Owner for each goroutine, timer, subscription; idempotent retries; timeouts set |
| Errors, logging | Failures returned or logged once at the right level; no secrets in logs |
| UI | `ui-check` run; screenshots current for the head |
| Tests | New test fails without the change; negative case present; no test that only restates the code |
