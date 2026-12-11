---
title: bsda migrate
---

# `bsda migrate`

Runs pending SQL migrations for the current backend.

```bash
bsda migrate
```

### Workspace Guard and Requirements

- Run from the backend root containing `.bsda/config.yaml`.
- Configure `.env` and ensure the database is reachable.
- The command has no options and rejects extra positional arguments.

### What Happens

1. Loads environment variables from `.env`.
2. Runs `dart run bin/migrate.dart`.
3. Creates `schema_migrations` if needed.
4. Sorts migration files by filename.
5. Skips migrations already recorded and empty SQL files.
6. Runs each pending migration and its tracking insert in a transaction.

### Database Safety

This command changes the configured database. Inspect migration SQL before applying it.

`bsda gen -m <name>` only creates a comment-only SQL file. Edit the SQL before migrating. For the example CRUD flow, create the `notes` table in the generated `*_create_notes_table.sql` file.

### Rerun Behavior

- Successfully applied migrations are recorded in `schema_migrations` and skipped on later runs.
- A failed migration is not marked applied; fix the SQL/database state before trying again.
