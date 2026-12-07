-- Согласования и учёт вызовов.
--
-- Правило: каждый вызов инструмента — строка. Необратимые операции закрыты
-- согласованием, которое спрашивается в том канале, откуда пришёл запрос:
-- chat (интерфейс DSH), telegram, max. Согласование живёт час и одноразовое.

begin;

create table if not exists conn.approvals (
  id            uuid primary key default gen_random_uuid(),
  connection_id uuid not null references conn.connections (id) on delete cascade,
  provider_code text not null,
  op_id         text not null,
  side          text not null check (side in ('read', 'write', 'irreversible')),
  params        jsonb not null default '{}'::jsonb,
  origin        text not null default 'chat' check (origin in ('chat', 'telegram', 'max', 'cli')),
  requested_at  timestamptz not null default now(),
  expires_at    timestamptz not null default now() + interval '1 hour',
  status        text not null default 'pending'
                check (status in ('pending', 'approved', 'denied', 'expired')),
  decided_at    timestamptz,
  decided_via   text,
  result        jsonb
);

create index if not exists approvals_pending on conn.approvals (status, requested_at desc);

-- Ссылка вызова на согласование: по ней видно, чем закончилась попытка.
alter table conn.calls
  add column if not exists approval_id uuid references conn.approvals (id) on delete set null;

-- Роли Supabase есть не в каждом Postgres (в чистом контейнере их нет), поэтому
-- выдача прав условная: миграция применима и в CI, и на живом инстансе.
do $$
begin
  if exists (select 1 from pg_roles where rolname = 'authenticator') then
    execute 'grant usage on schema conn to authenticator';
  end if;
  if exists (select 1 from pg_roles where rolname = 'authenticated') then
    execute 'grant all on all tables in schema conn to authenticated';
  end if;
  if exists (select 1 from pg_roles where rolname = 'service_role') then
    execute 'grant all on all tables in schema conn to service_role';
  end if;
end $$;


commit;
