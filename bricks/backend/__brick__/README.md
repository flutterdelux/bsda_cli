# {{backend_name}}

Backend API service built with [Shelf](https://pub.dev/packages/shelf), PostgreSQL, and the BSDA sequence flow (`Handler` -> `Service` -> `Repository`).

---

## Project Structure

```text
{{backend_name}}/
├── bin/
│   ├── server.dart          # HTTP server entry point
│   ├── migrate.dart         # Standalone database migration runner
│   └── seed.dart            # Standalone database seed runner
├── docs/
│   └── DEV.md               # Local & Docker development setup guide
├── lib/
│   └── src/
│       ├── shared/          # Converters, errors, extensions, middlewares, utils
│       └── v1/              # Versioned API features (handlers, services, repositories, models)
├── migrations/              # Timestamped SQL schema migration files
├── seeds/                   # Named SQL seed files, applied once
├── public/                  # Static files & uploaded media
├── docker-compose.yml       # PostgreSQL & API server container orchestration
└── Dockerfile               # Multi-stage AOT compiled production image
```

---

## Quick Start

1. Copy the environment configuration:
   ```bash
   cp .env.example .env
   ```
2. Start PostgreSQL, apply schema migrations and optional seed data, then launch the server:
   ```bash
   docker compose up -d postgres_db
   bsda migrate
   # Optional: apply committed, non-secret reference/fixture data
   bsda seed
   bsda serve
   ```
   For a disposable development database that needs a complete rebuild, use `bsda migrate --fresh --seed` instead of running the separate migration/seed steps. This drops all objects and data in the `public` schema.
3. Verify the server health endpoint:
   ```bash
   curl http://localhost:8080/health
   ```

For full setup instructions (including native PostgreSQL without Docker, full Docker stack simulation, and running multiple projects simultaneously), see **[Development Guide (`docs/DEV.md`)](docs/DEV.md)**.

Keep database schema changes in `migrations/` and data inserts in `seeds/`. Seed files are tracked by filename and run once. Do not store passwords or credentials in SQL seeds; use application-side logic with secrets from environment/secure input and dynamic password hashing for account bootstrap or password reset flows.
