---
sidebar_position: 2
---

# Getting Started

## Requirements

- Dart SDK compatible with `^3.10.7`.
- Docker and PostgreSQL for database-backed project tasks.
- Hurl installed if you intend to run `bsda hurl`.

`bsda doctor` reports whether the environment checks required by this project pass.

## Use from a local checkout

The package is not published yet. From the `bsda_cli` repository root, activate it globally for development:

```bash
dart pub get
dart pub global activate --source path .
bsda --help
```

Alternatively, invoke the executable directly:

```bash
dart run bin/bsda_cli.dart --help
```

## Create a backend workspace

```bash
bsda create api_server --example
cd api_server
```

The `--example` option asks the scaffold to populate its `.bsda/run.sh` with an example batch. The `--roles` option accepts a comma-separated role list, and `--drb` runs build_runner after project generation.

## Generate a version and feature

```bash
bsda gen --ver v1
bsda gen --ver v1 -f notes
```

Then generate a model and API sequence (adapt model and request names to the generated project):

```bash
bsda gen --ver v1 -f notes --model note -p 'String:id' -p 'String:title' --table notes
bsda gen --seq create_note --act post --path /notes -f notes --ver v1 --hurl
```

A sequence connects a Shelf handler, service, and repository operation. Optional model and request model inputs can be supplied with `--model` and `--req`; `--hurl` also adds a Hurl request block.

## Run the backend

```bash
bsda drb
bsda migrate
bsda serve
```

Use a separate terminal for API tests, if Hurl and the generated test files are ready:

```bash
bsda hurl --ver v1 -f notes
```

See the complete [command reference](commands.md) for removal, diagnostics, and other options.
