## 1.4.1

### Fixed

- Add missing `const` constructors to `UserRoleConverter` and `NullableUserRoleConverter` so they can be used as compile-time annotations.
- Fix `ModelTemplate` generation when handling `UserRole` and `UserRole?` properties (imports and converter annotations).

## 1.4.0

### Added

- `UserRoleConverter` and `NullableUserRoleConverter` in the generated backend shared converters (`lib/src/shared/converters/user_role_converter.dart`).
- Automatic `@UserRoleConverter()` and `@NullableUserRoleConverter()` annotations in generated Freezed models for `UserRole` and `UserRole?` properties.

## 1.3.0

### Added

- Generate secure PBKDF2 password hashes for database seeders and authentication setup with `bsda hash-password "<plain_password>"`.

## 1.2.0

### Added

- Download and set up BSDA architecture and CLI documentation bundles (`AGENTS.md`, `.bsda/architecture/`, `.bsda/cli/`) for IDE AI agents with `bsda agent`.
- Automatically add `.bsda/architecture/` and `.bsda/cli/` to `.gitignore` when setting up AI agent bundles.

### Fixed

- User role template for test generation.

## 1.1.0

### Added

- Generate named SQL seed files with `bsda gen --seed <seed_name>` and remove unapplied files with `bsda rm --seed <seed_name>`.
- Run pending, tracked seed files through `bsda seed` and the generated `DatabaseSeeder` runtime.
- Protect applied seed files from removal, using a seed tracking table separate from `schema_migrations`.
- Reset the PostgreSQL `public` schema and re-run all migrations with `bsda migrate --fresh`; optionally follow with pending seeds using `--seed`.
- Protect production databases from fresh resets when `IS_PROD=true`, requiring the explicit `--force` flag.
- Resolve sequence `--model` from the feature's `models/` directory first, then fall back to `lib/src/shared/models/`; keep `--req` scoped to the feature.

### Fixed

- Code response helper from `Invalid_Input` to `INVALID_INPUT`.
- Multi-statement SQL execution in migrations.
- Return `UserRole` directly from `readRoleFromClaims`.

## 1.0.3

### Fixed

- Rebuild bundle for 1.0.2

## 1.0.2

### Changed

- Log all HTTP requests at `INFO` level in the backend template's `requestLoggerMiddleware` instead of switching to `WARNING` or `SEVERE` by status code.


## 1.0.1

### Fixed

- Remove leftover `v1` import, dependency v1 registration, and router mount from the backend template's `bin/server.dart`.

## 1.0.0

Initial release of the BSDA CLI.

### Added

- Workspace scaffolding for Shelf-based Dart backend projects.
- Generators for API versions, features, Freezed/JsonSerializable models, handler-service-repository sequences, and timestamped SQL migrations.
- Commands for removing generated resources, running the backend, serving the Shelf app, applying migrations, running Hurl tests, and checking the local development environment.
- Documentation site with GitHub Pages.
