# BSDA CLI

[![codecov](https://codecov.io/github/flutterdelux/bsda_cli/graph/badge.svg)](https://codecov.io/github/flutterdelux/bsda_cli)

**Backend Sequence Driven Architecture (BSDA) CLI** is a toolkit for scaffolding Dart Shelf backends and generating API sequences across handlers, services, and repositories. Version `1.0.0` is released; the broader BSDA architecture and generated structures will continue to evolve.

## Documentation

See the [BSDA CLI documentation](https://flutterdelux.github.io/bsda_cli/) for setup instructions, architecture notes, and command reference.

## Requirements

- Dart SDK `^3.10.7`
- Docker and PostgreSQL for the database-backed workflow
- Hurl for running API tests with `bsda hurl`

Run `bsda doctor` to check the local environment.

## Install

```bash
dart pub global activate bsda_cli
bsda --version
```

## Quick start

```bash
bsda create notes_api --example
cd notes_api
bsda run
# Edit migrations/*_create_notes_table.sql to create the notes table.
bsda migrate
bsda serve
# In another terminal, from notes_api:
bsda hurl --ver v1 -f note
```

For a disposable development database reset, reapply all migrations and seeds with `bsda migrate --fresh --seed`. This drops every object and row in PostgreSQL's `public` schema. Production (`IS_PROD=true`) requires an additional `--force` override.

The `--example` batch generates the sample note API and its Hurl tests. See [Getting Started](https://flutterdelux.github.io/bsda_cli/docs/getting-started) and the [command reference](https://flutterdelux.github.io/bsda_cli/docs/commands) for setup details and command behavior.

## Database seeds

Keep schema changes in migration files and insert/reference data in named seed files:

```bash
bsda gen --seed initial_roles
# Edit seeds/initial_roles.sql; do not put credentials or password hashes in SQL.
bsda seed
```

Seed files are tracked separately and applied once. `bsda rm --seed <seed_name>` removes only a seed that has not been applied. For password bootstrap/reset, use application-side logic that reads secrets securely and hashes passwords dynamically.