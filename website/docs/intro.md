---
sidebar_position: 1
---

# BSDA CLI

BSDA means **Backend Shelf Dart Architecture**. BSDA CLI is the companion developer tool for creating Dart backend workspaces based on Shelf and generating recurring project components.

This documentation describes the current implementation in the repository. BSDA's architecture is still under active development; generated structures and command options may change before the first public release.

## What the CLI currently provides

- Creates a backend workspace from the included Mason brick.
- Generates API version and feature structures, Freezed/JsonSerializable models, handler-service-repository sequences, and SQL migration files.
- Removes generated versions, features, models, sequences, and migrations.
- Runs workspace scripts, starts the local Shelf server, applies migrations, and runs Hurl API tests.
- Checks environment prerequisites with `bsda doctor`.

Start with [Getting Started](getting-started.md), then use the [command reference](commands.md). For architectural scope and current boundaries, see [Architecture](architecture.md).
