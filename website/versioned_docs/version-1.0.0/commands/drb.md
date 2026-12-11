---
title: bsda drb
---

# `bsda drb`

Runs build_runner from the current backend workspace.

```bash
bsda drb
```

### Workspace Guard and Options

- Run from the backend root containing `.bsda/config.yaml`.
- No command-specific options are supported; extra positional arguments are rejected.

### What Happens

Runs `dart run build_runner build --delete-conflicting-outputs` to regenerate outputs. Conflicting generated files may be deleted. This command does not start the server.

### Rerun Behavior

- Run after adding models or changing annotations that need generated code.
- It can be run again after source changes; review generated/deleted files before committing.
