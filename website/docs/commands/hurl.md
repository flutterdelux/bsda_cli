---
title: bsda hurl
---

# `bsda hurl`

Runs Hurl API tests against a server that is already running.

## Syntax

```bash
bsda hurl [--ver <version>] [-f <feature>] [--detail]
```

- `--ver <version>`: optional API-version directory.
- `-f, --feature <feature>`: optional feature Hurl file. Requires `--ver`.
- `--detail`: add Hurl's verbose request and response output.

### Target Selection

| Arguments | Target |
| --- | --- |
| No options | `test/hurl/` |
| `--ver <version>` | `test/hurl/<version>/` |
| `--ver <version> -f <feature>` | `test/hurl/<version>/<feature>.hurl` |

The resolved target must exist. A feature cannot be selected without a version.

## Example

```bash
# Run the note feature's Hurl file against the running server
bsda hurl --ver v1 -f note
```

### What Happens

1. Checks that Hurl is installed and runnable.
2. Loads the environment and resolves the target host/port. Defaults are localhost and port 8080.
3. Runs `hurl --test --variable host=... <target>`.
4. Adds `--verbose` when `--detail` is provided.

### Requirements and Rerun Behavior

- Start the server with `bsda serve` before running tests. `bsda hurl` does not start the server.
- This command does not generate or modify Hurl test files.
- The example `bsda run` batch generates the Hurl cases. Re-running tests reruns those existing files against the current server state.
