---
sidebar_position: 2
---

# Getting Started

## 1. Install

Install the CLI globally:

```bash
dart pub global activate bsda_cli
bsda --version
```

If the `bsda` executable is not on your PATH, add Dart's pub cache `bin` directory to PATH.

## 2. Create the example backend

The `--example` flag writes a ready-to-run set of generation commands to `.bsda/run.sh`. Those commands create the `v1` API, a `note` feature, models and CRUD sequences, Hurl tests, then run code generation/import cleanup and create a notes migration file.

```bash
bsda create notes_api --example
cd notes_api
bsda run
```

`bsda run` executes `.bsda/run.sh` from the backend directory. It does not start the server or apply database migrations.

## 3. Edit and apply the notes migration

Open the generated file matching `migrations/*_create_notes_table.sql`, replace its comment-only contents with SQL that creates the `notes` table, and save it. The generated repository expects the fields defined by the example `note` model: `id`, `title`, `content`, `created_at`, and `updated_at`.

For example, the migration can contain:

```sql
CREATE TABLE notes (
	id SERIAL PRIMARY KEY,
	title TEXT NOT NULL,
	content TEXT NOT NULL,
	created_at TIMESTAMPTZ NOT NULL,
	updated_at TIMESTAMPTZ NOT NULL
);
```

Apply pending migrations using the backend's `.env` database configuration:

```bash
bsda migrate
```

Set up the database and required environment values before migrating. Copy `.env.example` to `.env`, then configure `.env` for your local PostgreSQL instance.

## 4. Start the server and test the API

Start the Shelf server:

```bash
bsda serve
```

In another terminal, from the `notes_api` directory, run the Hurl tests created by `bsda run`:

```bash
bsda hurl --ver v1 -f note
```

`bsda hurl` targets the running server; it does not start it. Install Hurl and ensure the backend's configured host and port are reachable. For command options and behavior, see the [command reference](commands.md).
