---
title: bsda fix-import
---

# `bsda fix-import`

Applies Dart fixes for directive ordering and unused imports in the current backend.

```bash
bsda fix-import
```

### Workspace Guard and Options

- Run from the backend root containing `.bsda/config.yaml`.
- No command-specific options are supported; extra positional arguments are rejected.

### What Happens

Runs `dart fix --apply --code=directives_ordering --code=unused_import` to reorder directives and remove imports Dart considers unused.

### Rerun Behavior

- Re-running applies the same fixes to the current source; after a clean pass it should have no further changes.
- The command modifies Dart source. Review the diff, especially for imports intentionally consumed by external tooling.
