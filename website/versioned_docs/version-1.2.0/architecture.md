---
sidebar_position: 3
---

# Architecture (current implementation)

**Backend Sequence Driven Architecture** focuses on backend development around the **Handler → Service → Repository** sequence. BSDA CLI provides tooling for Dart backends built with Shelf. The detailed architecture specification will be maintained separately; this page documents the CLI's current generated workflow rather than treating an unfinished specification as a stable contract.

## Current generated workflow

1. `bsda create` scaffolds a Shelf backend project and writes BSDA workspace metadata under `.bsda/`.
2. `bsda gen --ver` creates an API version structure.
3. `bsda gen --ver ... -f ...` creates a feature scaffold, including handler, service, repository, and model-related structure.
4. Model generation creates Freezed and JsonSerializable model artifacts.
5. Sequence generation wires an operation across the **Handler → Service → Repository** path, with an HTTP action and route. Optional request/return models can be provided.
6. Migration generation creates timestamped SQL migration files; `bsda migrate` applies pending migrations using project environment configuration.

## Runtime and maintenance

- `bsda serve` starts the local Shelf server using the project's `.env` configuration.
- `bsda hurl` invokes Hurl tests associated with a version and optionally a feature.
- `bsda drb` runs build_runner; `bsda fix-import` organizes imports.
- `bsda run` executes the generated `.bsda/run.sh` batch script.

The CLI is a generator and workflow tool; the full architectural rationale and conventions are documented separately. Treat generated code as a starting point and review it against your application's requirements.
