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
