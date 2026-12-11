# BSDA CLI

[![codecov](https://codecov.io/github/flutterdelux/bsda_cli/graph/badge.svg)](https://codecov.io/github/flutterdelux/bsda_cli)

**Backend Sequence Driven Architecture (BSDA) CLI** is a toolkit for scaffolding Dart Shelf backends and generating API sequences across handlers, services, and repositories. Version `1.0.0` is the initial release; the broader BSDA architecture and generated structures will continue to evolve.

## Documentation

See the [BSDA CLI documentation](https://flutter-delux.github.io/bsda_cli/) for setup instructions, architecture notes, and command reference.

## Requirements

- Dart SDK `^3.10.7`
- Docker and PostgreSQL for the database-backed workflow
- Hurl for running API tests with `bsda hurl`

Run `bsda doctor` to check the local environment.

## Install

After `1.0.0` is published, install the CLI from pub.dev:

```bash
dart pub global activate bsda_cli
bsda --version
```

To run from a source checkout before publication or while contributing:

```bash
dart pub global activate --source path .
```

Or run it without global activation:

```bash
dart run bin/bsda_cli.dart --help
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

The `--example` batch generates the sample note API and its Hurl tests. See [Getting Started](https://flutter-delux.github.io/bsda_cli/docs/getting-started) and the [command reference](https://flutter-delux.github.io/bsda_cli/docs/commands) for setup details and command behavior.

## Development status

BSDA CLI is at its initial `1.0.0` release. Commands and generated project structure may evolve as the architecture matures. See [CHANGELOG.md](CHANGELOG.md) for release notes.
