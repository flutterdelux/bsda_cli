---
title: bsda doctor
---

# `bsda doctor`

Checks whether local tools and environment configuration are ready for BSDA workflows.

```bash
bsda doctor
```

### Workspace Guard

- Can run from any directory; it does not require a workspace config.
- Project-specific checks run only when `.bsda/config.yaml` exists in the current directory.

### What Happens

1. Checks that Dart is available.
2. Checks Docker daemon readiness.
3. Checks Hurl availability; Hurl is optional.
4. When run inside a workspace, checks `.env` for `PORT`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, and `JWT_SECRET`.
5. Probes the configured database host/port with a socket connection.

### Interpreting Results

- The socket probe checks network reachability only; it does not authenticate or verify the database/schema.
- An unreachable PostgreSQL port is a warning.
- Missing required environment values or failed required tool checks can produce a non-zero exit status.
- Run from the backend root to include the workspace-specific checks.
