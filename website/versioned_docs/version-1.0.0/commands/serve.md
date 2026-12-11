---
title: bsda serve
---

# `bsda serve`

Starts the Shelf backend from the current workspace.

```bash
bsda serve
```

### Workspace Guard and Requirements

- Run from the backend root containing `.bsda/config.yaml`.
- The command has no options and rejects extra positional arguments.
- Configure the application's required environment values before starting.

### What Happens

1. Loads the process environment.
2. Overlays values from `.env` when that file exists.
3. Runs `dart run bin/server.dart` and streams its output.
4. Remains attached to the server process until it exits; use the terminal interrupt to stop it.

### Related Commands

- `bsda serve` does not start PostgreSQL or apply migrations.
- Run `bsda migrate` first when the database schema needs updating.
- Keep the server running in one terminal while running `bsda hurl` in another.
