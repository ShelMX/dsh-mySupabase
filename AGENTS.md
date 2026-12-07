# AGENTS.md — dsh-mySupabase

Protocol for an agent that installs, upgrades or repairs this stack.
Read [README.md](README.md) first; read the repository rules in
`ShelMX/dsh-templates` before changing files here.

## Step 1. Check correspondence

Before anything else, find out what already exists:

```bash
docker ps --filter name=supabase-db --format '{{.Names}} {{.Status}}'
docker volume ls | grep -i supabase
```

- A running `supabase-db` means the stack is installed: do not start a second
  copy, work with the existing one.
- A volume without a container means data was left behind: back it up before
  recreating the stack, never delete it to "start clean".
- No docker at all means this server cannot host the stack: say so and stop,
  do not install docker on a server that has other tenants.

## Step 2. Port the code (optional)

Only when the owner asks to move data from another Postgres:

```bash
pg_dump --format=custom --no-owner "$SOURCE_URL" > /tmp/dump.pgcustom
pg_restore --no-owner --clean --if-exists -d "$TARGET_URL" /tmp/dump.pgcustom
```

Check row counts in `conn.connections`, `jobs.tasks` and `ui.connectors` before
and after, and keep the dump until the owner confirms.

## Step 3. Install

```bash
git clone https://github.com/ShelMX/dsh-mySupabase.git
cd dsh-mySupabase
cp .env.example .env          # set POSTGRES_PASSWORD
./scripts/install.sh
```

`install.sh` starts the compose stack, waits for `pg_isready`, then applies every
`sql/*.sql` in numeric order. Re-running it is safe: migrations are idempotent.

## Step 4. Dependencies (optional)

```bash
apt-get install -y postgresql-client   # only for manual psql work
```

Python: `psycopg[binary]` when a script talks to the database directly.

## Step 5. Configure and verify

```bash
./scripts/verify.sh
docker exec supabase-db psql -U postgres -d postgres -c "\dn"
```

Expected: containers `healthy`, port `8001` answering, schemas `conn`, `jobs`,
`ui`, `logs` present. If a migration fails, the script stops at that file and
prints its name — fix forward with a new numbered file, never edit an applied one.

## Rollback

- Stop: `docker compose down` (keeps volumes).
- Restore schema: `psql -f sql/00N_<name>_down.sql` when the migration ships one.
- Restore data: `pg_restore` from the dump taken in step 2.

## Boundaries

- Do not bind Studio to `0.0.0.0`.
- Do not put secrets in SQL files, README or commit messages.
- Do not drop a volume to fix a failed migration.
