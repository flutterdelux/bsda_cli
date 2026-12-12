---
title: bsda create
---

# `bsda create`

Creates a new Dart Shelf backend workspace in a child directory of the current working directory.

## Syntax

```bash
bsda create <backend_name> [--roles "user,admin"] [--drb] [--example]
```

### Options

- `<backend_name>`: required; use lowercase `snake_case`.
- `--roles <roles>`: optional comma-separated role list. Values are trimmed; duplicates and empty entries are discarded. The default role is `user`.
- `--drb`: run build_runner after installing project dependencies.
- `--example`: write the sample CRUD command batch to `.bsda/run.sh`.

### What Happens

1. Validates the backend name and checks that the destination does not exist.
2. Runs `dart create -t server-shelf --no-pub` for the new backend.
3. Removes the default `test/` scaffold.
4. Creates `.bsda/config.yaml` and `.bsda/run.sh`.
5. Copies BSDA backend files, including `.env.example`, server/migration scripts, and Docker assets.
6. Installs the backend dependencies.
7. If `--drb` is set, runs build_runner after installation.
8. If `--example` is set, places sample version/feature/model/sequence/Hurl/migration generation commands in `.bsda/run.sh`.

## Example

```bash
bsda create notes_api --example
cd notes_api
bsda run
```

The `--example` flag is recommended for the guided CRUD flow. Without it, `.bsda/run.sh` contains only the minimal Bash setup.

### Workspace Guard and Safety

- Run from the parent directory where the new backend folder should be created.
- The destination must not already exist. Existing paths are rejected, not overwritten.
- Copy `.env.example` to `.env` and configure it yourself before database commands.

### Rerun Behavior

- Re-running with the same backend name stops because the destination already exists.
- If a later scaffolding or dependency-install step fails, a partial directory may remain. Review or remove it before retrying.
- `--drb` can replace conflicting generated files.
