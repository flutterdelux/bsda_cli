# Development Guide — {{backend_name}}

This guide explains how to configure the environment and run the backend server and PostgreSQL database for **{{backend_name}}**.

---

## 1. Initial Setup

1. Copy the environment template (if `.env` does not exist yet):
   ```bash
   cp .env.example .env
   ```
2. Verify the default values in `.env`:
   ```env
   PORT=8080
   STORAGE_BASE_URL=http://localhost:8080

   DB_HOST=localhost
   DB_PORT=5432
   DB_NAME={{backend_name}}_db
   DB_USER=root
   DB_PASSWORD=rootpassword
   ```

---

## 2. Running the Backend & Database (3 Scenarios)

### Scenario A: Local Backend + Docker Database *(Recommended for Daily Development)*
Provides the fastest feedback loop (1–2 second restarts and direct IDE debugging) while keeping PostgreSQL cleanly isolated in Docker.

1. Start your Docker runtime (Colima / Docker Desktop):
   ```bash
   colima start
   ```
2. Start only the PostgreSQL container:
   ```bash
   docker compose up -d postgres_db
   ```
3. Run pending database migrations:
   ```bash
   bsda migrate
   ```
4. Optionally apply SQL seed files (non-secret reference or fixture data):
   ```bash
   bsda seed
   ```
5. Start the local backend server:
   ```bash
   bsda serve
   ```

To completely rebuild a disposable development database and reapply every migration and seed, use:

```bash
bsda migrate --fresh --seed
```

This drops all objects/data in the `public` schema. When `IS_PROD=true`, also passing `--force` is required; do not use this workflow against a production database.

---

### Scenario B: Local Backend + Local Database *(Without Docker)*
Use this setup when PostgreSQL is installed natively on your machine (e.g., via Homebrew or Postgres.app).

1. Ensure the Docker PostgreSQL container is stopped to avoid port `5432` conflicts:
   ```bash
   docker compose stop postgres_db
   ```
2. Start the local PostgreSQL service and create the default user and database:
   ```bash
   brew services start postgresql@16
   psql postgres -c "CREATE USER root WITH SUPERUSER PASSWORD 'rootpassword';"
   psql postgres -c "CREATE DATABASE {{backend_name}}_db OWNER root;"
   ```
3. Run migrations, optionally apply seeds, and start the local server:
   ```bash
   bsda migrate
   bsda seed
   bsda serve
   ```

---

### Scenario C: Docker Backend + Docker Database *(Pre-Deployment / Production Simulation)*
Runs the entire stack (`api_server` + `postgres_db`) inside Docker containers to mirror the production environment.

1. Ensure no local server (`bsda serve`) is occupying port `8080`.
2. Build and start all services:
   ```bash
   docker compose up -d --build
   ```
3. *(Optional)* If auto-migration in `bin/server.dart` is disabled, you can still run migrations from your host machine using the shortest command:
   ```bash
   bsda migrate
   ```
   Or execute the compiled migrator directly inside the running container (useful on production servers without Dart SDK):
   ```bash
   docker compose exec api_server /app/bin/migrate
   ```
4. Stopping containers:
   * Stop only the API server (keeps the database running):
     ```bash
     docker compose stop api_server
     ```
   * Stop all containers:
     ```bash
     docker compose down
     ```

---

## 3. Running Multiple Projects Simultaneously

If you run another BSDA backend project at the same time on the same machine, update **`PORT`** and **`DB_PORT`** in the second project's `.env` file (for example, `PORT=8081` and `DB_PORT=5433`) to prevent port collisions.
