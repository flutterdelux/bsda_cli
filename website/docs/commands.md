---
sidebar_position: 4
---

# Command Reference

The command surface below reflects the commands registered in the current `bsda` executable. Use `bsda <command> --help` where supported for the live parser help.

## Global options

```bash
bsda --help
bsda --version
```

`--version` prints the CLI version. `bsda doctor` checks Dart, Docker, Hurl, `.env`, and PostgreSQL readiness.

## Workspace creation

### `create`

```bash
bsda create <backend_name> [--roles "user,admin"] [--drb] [--example]
```

Creates a Shelf backend workspace. `--roles` accepts comma-separated roles; `--drb` runs build_runner after scaffolding; `--example` fills the generated `.bsda/run.sh` with an example.

## Generation

`gen` dispatches based on the provided options:

| Purpose | Syntax |
| --- | --- |
| API version | `bsda gen --ver <version>` |
| Feature | `bsda gen --ver <version> -f <feature>` |
| Model | `bsda gen --ver <version> -f <feature> --model <name> -p "<type>:<name>[:default]" [--table <table>]` |
| Handler/service/repository sequence | `bsda gen --seq <name> --act <get\|post\|put\|patch\|delete> --path <route> -f <feature> --ver <version> [--list] [--model <model>] [--req <request_model>] [--hurl]` |
| SQL migration | `bsda gen -m <migration_name>` |

For model generation, repeat `-p` to define additional properties. Migration names use `snake_case` and the generated file is timestamped. Sequences accept HTTP actions `get`, `post`, `put`, `patch`, or `delete`; `--list` marks a list return, and `--hurl` generates or appends a request block.

## Removal

`rm` removes generated project artifacts. Review the target carefully before running it.

| Purpose | Syntax |
| --- | --- |
| API version | `bsda rm --ver <version>` |
| Feature | `bsda rm -f <feature> --ver <version>` |
| Model | `bsda rm --model <model_name> --ver <version> -f <feature>` |
| Sequence | `bsda rm --seq <sequence_name> --ver <version> -f <feature>` |
| Migration | `bsda rm -m <migrations/file.sql>` |

## Development and runtime

| Command | Behavior |
| --- | --- |
| `bsda drb` | Runs build_runner in the backend workspace. |
| `bsda fix-import` | Organizes/fixes Dart imports in the backend. |
| `bsda run` | Runs the `.bsda/run.sh` batch script. |
| `bsda serve` | Starts the local Shelf server using project `.env` configuration. |
| `bsda migrate` | Applies pending SQL migrations using project `.env` configuration. |
| `bsda hurl [--ver <version>] [-f <feature>] [--detail]` | Runs Hurl API tests; `--detail` prints request/response details. |
| `bsda doctor` | Checks local tooling and environment readiness. |
