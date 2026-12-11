---
title: bsda run
---

# `bsda run`

Runs `.bsda/run.sh` from the backend root containing `.bsda/config.yaml`.

```bash
bsda run
```

### Workspace Guard

- Run from the backend root containing `.bsda/config.yaml`.
- `.bsda/run.sh` must exist; extra positional arguments are rejected.

### What Happens

1. Locates Bash. On Windows, checks common Git-for-Windows locations before using `bash` from PATH.
2. Starts `.bsda/run.sh` with the backend directory as its working directory.
3. Streams script output and returns its exit status.

### Example Batch Effects

For `bsda create <name> --example`, the generated script:

1. Generates a v1 `note` feature and CRUD models/sequences.
2. Adds Hurl tests for the generated sequences.
3. Runs build_runner and import cleanup.
4. Creates a notes migration file.

The batch does **not** apply the migration or start the server. Review the script before execution: BSDA does not validate its commands, and it can run arbitrary shell commands. The generated script uses `set -e` and stops on its first failing command.

### Rerun Behavior

- The example batch is intended to run once on a fresh workspace. A second run reaches existing version/feature directories and fails rather than recreating them.
- The CLI does not make the script idempotent; behavior on rerun depends on the script's contents.
