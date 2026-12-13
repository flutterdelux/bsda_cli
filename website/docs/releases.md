---
sidebar_position: 5
---

# Releases

## 1.4.1 - Latest

BSDA CLI `1.4.1` is published. This patch release fixes `UserRole` converter constructors and `ModelTemplate` generation for `UserRole` and `UserRole?` properties.

### Fixed and changed

- Added missing `const` constructors to `UserRoleConverter` and `NullableUserRoleConverter` so they work as compile-time annotations.
- Fixed `ModelTemplate` generation when handling `UserRole` and `UserRole?` properties (imports and converter annotations).

## 1.4.0

BSDA CLI `1.4.0` is published. This release adds built-in `UserRole` JSON converters and automatic model annotations for `UserRole` and `UserRole?` properties.

### Added

- `UserRoleConverter` and `NullableUserRoleConverter` in the generated backend shared converters (`lib/src/shared/converters/user_role_converter.dart`).
- Automatic `@UserRoleConverter()` and `@NullableUserRoleConverter()` annotations when generating Freezed models with `UserRole` or `UserRole?` fields.

## 1.3.0

BSDA CLI `1.3.0` is published. This release adds PBKDF2 password hash generation via `bsda hash-password` to support database seeding and authentication setup.

### Added

- Password hash generation with `bsda hash-password "<plain_password>"`: generates cryptographically secure PBKDF2-HMAC-SHA256 hashes using the backend workspace's `bin/hash_password.dart` runner.

## 1.2.0

BSDA CLI `1.2.0` is published. This release adds AI agent workspace context setup via `bsda agent` and fixes test template generation.

### Added

- AI agent context bundle setup with `bsda agent`: downloads and extracts BSDA architecture (`AGENTS.md`, `.bsda/architecture/`) and CLI reference documentation (`.bsda/cli/`) directly into the workspace root.
- Automatic `.gitignore` updates to exclude `.bsda/architecture/` and `.bsda/cli/` from version control.

### Fixed and changed

- User role template in generated test files.

## 1.1.0

BSDA CLI `1.1.0` is published. This release adds seed management, fresh database resets, and shared return-model lookup for generated sequences.

### Added

- Named SQL seed files: generate with `bsda gen --seed <seed_name>`, run pending seeds with `bsda seed`, and remove only unapplied seed files with `bsda rm --seed <seed_name>`.
- Tracked seed execution using a `database_seeds` table separate from `schema_migrations`.
- Fresh development database reset with `bsda migrate --fresh`; use `--seed` to apply pending seed data after migrations.
- Production protection for `--fresh`: when `IS_PROD=true`, the generated runner requires the explicit `--force` override.
- Sequence return-model lookup now checks the selected feature's `models/` folder first, then `lib/src/shared/models/`.

### Fixed and changed

- Migration execution supports multi-statement SQL files.
- The response code for invalid input is normalized to `INVALID_INPUT`.
- `readRoleFromClaims` returns a `UserRole` directly.
- The backend template's `roleMiddleware` accepts `Set<UserRole>`.

### Upgrade notes

- `bsda migrate --fresh` drops **all** objects and data in PostgreSQL's `public` schema before replaying migrations. It is destructive and intended only for databases that can be reset.
- `--req` remains scoped to `lib/src/<version>/<feature>/models/`; only the return `--model` can fall back to `lib/src/shared/models/`.
- SQL seeds run once by filename. Do not put credentials or password hashes in seed SQL; use application-side logic with securely supplied secrets and dynamic password hashing for account bootstrap/reset.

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
