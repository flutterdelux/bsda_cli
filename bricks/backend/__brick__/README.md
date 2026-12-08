# {{backend_name}}

Backend API service built with [Shelf](https://pub.dev/packages/shelf), PostgreSQL, and **BSDA Layered Architecture** (`Handler` -> `Service` -> `Repository`).

---

## Project Structure

```text
{{backend_name}}/
├── bin/
│   ├── server.dart          # HTTP server entry point
│   └── migrate.dart         # Standalone database migration runner
├── docs/
│   └── DEV.md               # Local & Docker development setup guide
├── lib/
│   └── src/
│       ├── shared/          # Converters, errors, extensions, middlewares, utils
│       └── v1/              # Versioned API features (handlers, services, repositories, models)
├── migrations/              # Timestamped SQL migration files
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
2. Start PostgreSQL, run migrations, and launch the server:
   ```bash
   docker compose up -d postgres_db
   bsda migrate
   bsda serve
   ```
3. Verify the server health endpoint:
   ```bash
   curl http://localhost:8080/health
   ```

For full setup instructions (including native PostgreSQL without Docker, full Docker stack simulation, and running multiple projects simultaneously), see **[Development Guide (`docs/DEV.md`)](docs/DEV.md)**.
