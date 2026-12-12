---
title: bsda migrate
---

# `bsda migrate`

Runs pending SQL migrations for the current backend.

```bash
bsda migrate
```

To rebuild a development database from scratch and apply every migration:

```bash
bsda migrate --fresh
```

To also apply pending seeds after the migrations:

```bash
bsda migrate --fresh --seed
```

### Workspace Guard and Requirements

- Run from the backend root containing `.bsda/config.yaml`.
- Configure `.env` and ensure the database is reachable.
- `--fresh`: drop and recreate the PostgreSQL `public` schema before applying migrations.
- `--seed`: run pending seeds after migrations. It can also be used without `--fresh` to run pending migrations and then pending seeds.
- `--force`: required with `--fresh` only when `.env` has `IS_PROD=true`.
- `--force` without `--fresh` is rejected.

### What Happens

1. Loads environment variables from `.env` and runs `dart run bin/migrate.dart`.
2. With `--fresh`, drops/recreates `public`, removing its tables, data, migration/seed tracking tables, and other schema objects.
3. Creates `schema_migrations` if needed, sorts migration files by filename, and runs migrations not yet tracked.
4. With `--seed`, runs pending seeds after migrations complete.

### Database Safety

This command changes the configured database. `--fresh` is destructive: it removes **all** objects and data in `public`, not just tables created by BSDA. Objects such as extensions installed into `public` are also removed and may need to be recreated by migrations. Use only against a database you intend to reset. When `IS_PROD=true`, the generated runner refuses `--fresh` unless `--force` is also present. `--force` is an explicit override, not a safety check.

`bsda gen -m <name>` only creates a comment-only SQL file. Edit the SQL before migrating. For the example CRUD flow, create the `notes` table in the generated `*_create_notes_table.sql` file.

### Rerun Behavior

- Successfully applied migrations are recorded in `schema_migrations` and skipped on later runs.
- A failed migration is not marked applied; fix the SQL/database state before trying again.
- `--fresh` clears migration and seed tracking tables with the schema, so all migrations and (when `--seed` is used) all seeds run again.
