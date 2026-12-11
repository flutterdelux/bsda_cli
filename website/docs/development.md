---
sidebar_position: 5
---

# Development

From the repository root:

```bash
dart pub get
dart analyze
dart test
```

Run tests with coverage and produce LCOV locally:

```bash
dart test --coverage=coverage
dart pub global activate coverage
dart pub global run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info --report-on=lib
```

The GitHub Actions workflow runs tests and uploads `coverage/lcov.info` to Codecov. The repository's Codecov badge displays coverage after the repository is enabled/configured in Codecov.

## Documentation site

```bash
cd website
npm ci
npm start
```

Build and type-check the Docusaurus site with `npm run build` and `npm run typecheck`. Documentation changes on `main` deploy to GitHub Pages through the docs workflow.
