# BSDA CLI

[![codecov](https://codecov.io/github/flutterdelux/bsda_cli/graph/badge.svg)](https://codecov.io/github/flutterdelux/bsda_cli)

**Backend Shelf Dart Architecture (BSDA) CLI** is a work-in-progress toolkit for scaffolding Dart backend projects built on Shelf and generating common architecture components.

## Documentation

See the [BSDA CLI documentation](https://flutter-delux.github.io/bsda_cli/) for setup instructions, architecture notes, and command reference.

## Requirements

- Dart SDK `^3.10.7`
- Docker and PostgreSQL for the database-backed workflow
- Hurl for running API tests with `bsda hurl`

Run `bsda doctor` to check the local environment.

## Install

The first public release is not available yet. During development, activate the CLI from a local checkout:

```bash
dart pub global activate --source path .
```

Or run it without global activation:

```bash
dart run bin/bsda_cli.dart --help
```

## Quick start

```bash
bsda create api_server --example
cd api_server
bsda gen --ver v1
bsda gen --ver v1 -f notes
bsda gen --seq create_note --act post --path /notes -f notes --ver v1 --hurl
bsda serve
```

The generator options are validated by the CLI; consult the [command reference](https://flutter-delux.github.io/bsda_cli/docs/commands) for all supported options and prerequisites.

## Development status

BSDA CLI is in its initial development stage and has not yet been published. Commands and generated project structure may change before the first release. See [CHANGELOG.md](CHANGELOG.md) for the current development scope.
