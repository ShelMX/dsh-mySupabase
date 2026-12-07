# dsh-mySupabase

Self-hosted Supabase for DSH: one private database that keeps the owner's memory,
connectors, schedules and notes — on the owner's own server, behind a localhost
Studio — plus the SQL migrations this repository ships.

`ShelMX/dsh-mySupabase` · MIT (code) / CC BY 4.0 (documentation)

## What it does

- Runs a self-hosted Supabase stack (Postgres + Auth + Storage + Studio) from one
  `docker compose` file on the owner's server.
- Creates the owner's own schemas so products do not invent tables ad hoc:
  `conn` (connectors), `jobs`, `ui`, `logs`.
- Ships migrations as numbered SQL files, applied in order, safe to re-run.
- Keeps Studio reachable only over a tunnel: `https://dsh-supabase.your.domain`
  or `http://127.0.0.1:8001` through SSH.
- Provides checks an agent can run to confirm the stack is alive and the schema
  matches what the products expect.

## Requirements

- Linux server, 2 CPU, 4 GB RAM, 20 GB disk free.
- Docker Engine with the compose plugin (`docker compose version` works).
- PostgreSQL 15 or newer inside the stack (the compose file pins it).
- A free TCP port for Studio (`8001` by default).
- Optional: a domain for the tunnel, if Studio must be reachable from outside.

## Quick start

```bash
git clone https://github.com/ShelMX/dsh-mySupabase.git
cd dsh-mySupabase
./scripts/install.sh            # brings the stack up, waits for health
./scripts/verify.sh             # checks container, port, schema versions
```

## Install steps for an agent

The full protocol is in [AGENTS.md](AGENTS.md). Short form:

1. **Check correspondence** — is there already a Supabase stack here? `docker ps`
   for `supabase-db`; if yes, do not start a second one, reuse it.
2. **Port the code (optional)** — if the target server already keeps data in
   another Postgres, dump and restore it instead of starting empty.
3. **Install the plugin** — this repository is infrastructure, not a plugin; what
   gets installed as a plugin is `ShelMX/dsh-myConnects` (the panel) and
   `ShelMX/dsh-myMemory` (memory).
4. **Dependencies (optional)** — Python client library and `psql` only when the
   agent will run migrations by hand.
5. **Configure** — copy `.env.example` to `.env`, set the Postgres password, start
   the stack, run `verify.sh`, and keep the previous password in the password
   manager before changing it.

## Capabilities and limits

| Capability | Value | Cost |
|---|---|---|
| Postgres connection | 100 connections by default | free |
| Storage bucket | local disk | free |
| Studio | localhost only, behind a tunnel | free |
| External API calls | none | — |

No paid Google or Supabase cloud services are used: everything runs on the
owner's server.

## Security

- Studio is bound to `127.0.0.1`; only a tunnel exposes it.
- The Postgres password lives in `.env`, which is git-ignored; the repository
  ships `.env.example` with placeholders only.
- TLS is terminated by the tunnel (Cloudflare Tunnel or SSH), not by Postgres.
- The repository is scanned for secret literals in CI (`scripts/scan_secrets.py`
  from the organisation template) and refuses to publish keys.

## Layout

```
sql/           numbered migrations, applied in order
scripts/       install.sh, verify.sh
docs/          schema reference
AGENTS.md      five-step install and upgrade protocol for agents
```

## Releases

See [CHANGELOG.md](CHANGELOG.md). Tags follow `vMAJOR.MINOR.PATCH`; every tag has
release notes naming the migrations it adds.

## Related repositories

- [ShelMX/dsh-myConnects](https://github.com/ShelMX/dsh-myConnects) — registry of
  external services (connectors) that uses this database.
- Panels and memory for DSH: `ShelMX/dsh-myConnects` (panel) and the memory
  service built on this schema.
