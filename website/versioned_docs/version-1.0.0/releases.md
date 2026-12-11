---
sidebar_position: 5
---

# Releases

## 1.0.0 — Initial release

BSDA CLI `1.0.0` is the first release of the Backend Sequence Driven Architecture command-line tooling.

### Included

- Create a Shelf backend workspace from the BSDA backend scaffold.
- Generate API versions, features, Freezed/JsonSerializable models, handler-service-repository sequences, and SQL migrations.
- Remove generated versions, features, models, sequences, and migrations.
- Run build_runner and organize imports.
- Run a backend batch script, start the Shelf server, apply SQL migrations, and execute Hurl API tests.
- Check local environment prerequisites with `bsda doctor`.

### Requirements

- Dart SDK `^3.10.7`.
- Additional tools such as Docker, PostgreSQL, and Hurl are needed only for the corresponding database and API-test workflows.

See the [command reference](commands.md) for detailed usage and the [GitHub changelog](https://github.com/flutterdelux/bsda_cli/blob/main/CHANGELOG.md) for release notes and later updates.
