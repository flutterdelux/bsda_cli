---
sidebar_position: 3
---

# Architecture (current implementation)

**Backend Shelf Dart Architecture** is the intended expansion of the FSDA family for Dart backend services using Shelf. The architecture specification is not finalized yet. This page therefore documents the generator behavior present in this repository rather than presenting an unimplemented design as a stable contract.

## Current generated workflow

1. `bsda create` scaffolds a backend project from the Mason backend brick and writes BSDA workspace metadata under `.bsda/`.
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

Exact folder layouts, dependency rules, error handling conventions, and long-term architectural guarantees are still being designed. Treat generated code as an initial scaffold and verify it against the current source and project needs.
