# mail-tracker

A self-hosted, single-admin email open/click tracker: a Node.js server with a Postgres database, packaged with Docker Compose.

## What's inside

- `package.json` — the service manifest (`start: node dist/server.js`).
- `Dockerfile` — Node 22 (Alpine) image serving the built app on port 3000.
- `docker-compose.yml` — the app plus Postgres 16.
- `db/migrations/` — database migrations.

## Tech

Node.js, Postgres, Docker.

## Run

```sh
docker compose up --build
```

Set `POSTGRES_PASSWORD` (and optionally `POSTGRES_DB` / `POSTGRES_USER`) in the environment first.

## Status

Recovered build: the manifest is a reconstruction and the compiled `dist/` output is not committed in this repo — the packaging, configuration, and migrations are what is preserved here.
