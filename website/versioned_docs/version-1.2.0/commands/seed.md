---
title: bsda seed
---

# `bsda seed`

Runs pending SQL seed files from the current backend's `seeds/` directory.

```bash
bsda seed
```

### Workspace Guard and Requirements

- Run from the backend root containing `.bsda/config.yaml`.
- Configure `.env` and ensure the database is reachable.
- No command-specific options are supported.

### What Happens

1. Loads the backend environment and runs `dart run bin/seed.dart`.
2. Creates the separate `database_seeds` tracking table if it does not exist.
3. Sorts `seeds/*.sql` files by filename.
4. Skips seed files already recorded or containing no SQL.
5. Executes each pending SQL file and records its filename in the same transaction.

### Rerun Behavior and Safety

- Successfully applied seed files are skipped on subsequent runs.
- Each file plus its tracking record is transactional; a failed seed is not recorded as applied.
- Seeds run once by filename. Do not edit an applied seed expecting it to run again; create another seed for corrective/update data.
- Seed SQL is appropriate for non-secret reference or fixture data. Do not commit credentials or password hashes. For password bootstrap/reset, use application-side seeding that reads secrets from environment/secure input and hashes passwords dynamically.
- `bsda seed` does not apply schema changes. Use migrations for DDL and run `bsda migrate` first when needed.
