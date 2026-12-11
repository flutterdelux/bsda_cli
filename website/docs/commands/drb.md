---
title: bsda drb
---

# `bsda drb`

Runs build_runner in the current backend workspace.

```bash
bsda drb
```

### Workspace Guard and Options

- Run from the backend root containing `.bsda/config.yaml`.
- No command-specific options are supported; extra positional arguments are rejected.

### What Happens

Runs:

```bash
dart run build_runner build --delete-conflicting-outputs
```

- Regenerates build outputs and may delete conflicting generated files.
- Does not start the server.
- Run after adding models or changing annotations that need generated code.

### Rerun Behavior

- Safe to run again after source changes; build_runner recalculates generated output each time.
- Review generated/deleted files before committing.
