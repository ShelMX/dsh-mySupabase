# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
versioning: [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.1.0] — 2026-12-07

### Added
- Compose stack for self-hosted Supabase (Postgres 15, Studio on `127.0.0.1:8001`).
- Migrations `sql/001` … `sql/008`: `conn` schema (subjects, providers,
  connections, grants, journal, limits), `ui` schema for the panel, seed of the
  provider catalogue, journal and Gmail provider.
- `scripts/install.sh` (idempotent start + migrations) and `scripts/verify.sh`.
- `AGENTS.md` with the five-step install protocol and the rollback rules.
