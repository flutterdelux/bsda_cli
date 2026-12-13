---
title: bsda rm
---

# `bsda rm`

Removes a generated API version, feature, model, sequence, SQL migration, or unapplied SQL seed. The option combination selects the target. No removal command asks for confirmation.

### Workspace Guard and Safety

- Run from the backend root containing `.bsda/config.yaml`.
- Back up or commit local changes before removal.
- Version and feature removal are recursive and destructive.

## Remove an API version

```bash
bsda rm --ver v1
```

### What Happens

1. Verifies that the version exists.
2. Removes the version wiring from `bin/server.dart`.
3. Runs import cleanup.
4. Recursively deletes `lib/src/v1/` and `test/hurl/v1/` when present.

### Rerun Behavior

- A missing version is rejected; no deletion occurs.

## Remove a feature

```bash
bsda rm -f note --ver v1
```

### What Happens

1. Verifies that the version and feature exist.
2. Removes feature wiring from the version DI and router.
3. Runs import cleanup.
4. Recursively deletes the feature directory and removes its Hurl file if present.

### Rerun Behavior

- A missing version or feature is rejected; no deletion occurs.

## Remove a model

```bash
bsda rm --model note_create_request -f note --ver v1
```

### What Happens

1. Checks the feature handler, service, and repository for direct imports of the model.
2. Refuses removal if one of those files references the model.
3. Otherwise deletes the model and any `.freezed.dart` or `.g.dart` companions.

### Rerun Behavior

- A missing model file is reported as skipped, not as a failure.

## Remove a sequence

```bash
bsda rm --seq create_note -f note --ver v1
```

### What Happens

1. Finds and removes the matching handler route.
2. Removes the matching methods from handler, service, and repository.
3. Removes the sequence's Hurl block if present.
4. Organizes imports.

### Rerun Behavior

- Sequence model files are not required for removal.
- Missing generated routes/methods are skipped where possible.

## Remove a migration

```bash
bsda rm -m 20261211120000_create_notes_table.sql
```

### Options and Requirements

- `-m, --migration <file>`: migration filename or relative path. The runtime resolves the basename under `migrations/`.
- The configured database must be reachable for the applied-migration check.

### What Happens

1. Loads the backend `.env` values.
2. Checks whether the migration filename is recorded in `schema_migrations`.
3. Refuses to delete an applied migration; otherwise deletes the SQL file.

### Rerun Behavior

- A missing migration file is a warning/no-op.
- An applied migration cannot be removed through this command.

## Remove a seed

```bash
bsda rm --seed initial_roles
```

### Options and Requirements

- `--seed <name>`: required lowercase `snake_case` seed name.
- Run from the backend root. The configured database must be reachable to check the seed tracking table.

### What Happens

1. Loads `.env` and invokes `bin/rm_seed.dart`.
2. Checks whether `seeds/<seed_name>.sql` is recorded in `database_seeds`.
3. Deletes the file only when it has not been applied.

### Rerun Behavior

- Missing files are reported as a warning/no-op.
- Applied seeds cannot be removed; create a new corrective seed instead.

## Safety and reruns

### General Rerun Behavior

- Removal operations do not prompt for confirmation and do not roll back earlier changes if a later cleanup step fails.
- Review the operation report and repository diff after removal.
