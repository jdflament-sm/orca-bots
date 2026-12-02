# SQL and migrations

- Schema changes go to the repo that owns migrations, never into an app repo. With Atlas the migration directory is planned from the desired state and `atlas.sum` guards its integrity: do not hand-edit applied files or the sum. [Atlas: migration planning](https://atlasgo.io/versioned/diff)
- Deploy order: migrations, then servers, then web. A migration must be safe while the old code still runs (add before use, remove after the last reader is gone).
- Express invariants as constraints, not only in code: `NOT NULL` for required columns, `CHECK` for value rules. [PostgreSQL: Constraints](https://www.postgresql.org/docs/current/ddl-constraints.html)
- Large tables: "a standard index build locks out writes (but not reads) on the table until it's done"; use `CREATE INDEX CONCURRENTLY` where writes must continue. [PostgreSQL: CREATE INDEX](https://www.postgresql.org/docs/current/sql-createindex.html)
- Changing a column type: "It's often best to drop any constraints on the column before altering its type" and re-add them after. [PostgreSQL: Modifying Tables](https://www.postgresql.org/docs/current/ddl-alter.html)
- Go and Node models follow the schema by hand; review them against the migration.
- A repository builds a query in one method; derive conditions inline, no module-level SQL fragments, paginate in one place. Watch for N+1 queries and unbounded result sets.
- One-off data fixes go to the repo for one-off scripts, never into an app repo.
- Bots never connect to a database or run SQL: write the `SELECT`, the owner pastes the result.
