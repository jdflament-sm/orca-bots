# SQL and migrations

- Schema changes go to the repo that owns migrations, never into an app repo. With Atlas the migration directory is generated from the desired state and `atlas.sum` guards its integrity: do not hand-edit applied files or the sum. [Atlas: migration planning](https://atlasgo.io/versioned/diff)
- Deploy order: migrations, then servers, then web. A migration must be safe while the old code still runs.
- Express invariants as constraints, not only in code: `NOT NULL` for required columns, `CHECK` for value rules. [PostgreSQL: Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)
- Go and Node models follow the schema by hand; review them against the migration.
- A repository builds a query in one method; derive conditions inline, no module-level SQL fragments, paginate in one place.
- One-off data fixes go to the repo for one-off scripts, never into an app repo.
- Bots never connect to a database or run SQL: write the `SELECT`, the owner pastes the result.
