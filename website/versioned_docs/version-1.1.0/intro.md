---
sidebar_position: 1
---

# BSDA CLI

BSDA means **Backend Sequence Driven Architecture**. BSDA CLI is the companion developer tool for creating Dart backend workspaces with Shelf and generating backend sequences through the **Handler → Service → Repository** flow.

This documentation is prepared for the first BSDA CLI release, `1.0.0`. The CLI provides a practical starting structure for Shelf backends. The broader BSDA architecture specification is still evolving, so generated structures and command options may change in future releases.

## What the CLI currently provides

- Creates a backend workspace from the included Mason brick.
- Generates API version and feature structures, Freezed/JsonSerializable models, handler-service-repository sequences, and SQL migration files.
- Removes generated versions, features, models, sequences, and migrations.
- Runs workspace scripts, starts the local Shelf server, applies migrations, and runs Hurl API tests.
- Checks environment prerequisites with `bsda doctor`.

Start with [Getting Started](getting-started.md), then use the [command reference](commands.md). For architectural scope and current boundaries, see [Architecture](architecture.md).
