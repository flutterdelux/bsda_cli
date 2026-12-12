---
sidebar_position: 4
---

# Command Reference

BSDA CLI scaffolds a Shelf backend and generates API operations through the **Handler → Service → Repository** sequence. Each command page documents its syntax, requirements, execution steps, and rerun behavior.

Global help and version options:

```bash
bsda --help
bsda --version
```

## Workspace and code generation

- [`bsda create`](commands/create.md) creates a backend workspace. Use `--example` to prepare a note CRUD batch.
- [`bsda gen`](commands/gen.md) generates API versions, features, models, handler-service-repository sequences, migration files, and seed files. Sequence model lookup and seed generation behavior are documented in detail.
- [`bsda rm`](commands/rm.md) removes generated versions, features, models, sequences, migrations, or unapplied seeds. Review its deletion safeguards first.

## Runtime and maintenance

- [`bsda run`](commands/run.md) executes `.bsda/run.sh`.
- [`bsda drb`](commands/drb.md) regenerates build_runner outputs.
- [`bsda fix-import`](commands/fix-import.md) organizes directives and removes unused imports.
- [`bsda migrate`](commands/migrate.md) applies pending SQL migrations to the configured database.
- [`bsda seed`](commands/seed.md) applies pending SQL seed files once, tracking them separately from migrations.
- [`bsda serve`](commands/serve.md) starts the Shelf server.
- [`bsda hurl`](commands/hurl.md) runs Hurl tests against the running server.
- [`bsda doctor`](commands/doctor.md) checks local tools and project environment.

Use the [getting started workflow](getting-started.md) to create and run the complete example backend.
