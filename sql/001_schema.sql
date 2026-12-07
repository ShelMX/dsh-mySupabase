-- conn: реестр подключений к внешним сервисам (Supabase, база postgres)
-- Секреты сюда не попадают в открытом виде: только AES-256-GCM шифртекст (base64),
-- ключ живёт вне базы (refs.CONNECTORS_MASTER_KEY в ~/.dsh/.credentials.yaml).

create schema if not exists conn;

create table if not exists conn.users (
  id          text primary key,               -- 'owner' | 'user:<login>'
  title       text not null,
  kind        text not null check (kind in ('owner', 'member')),
  created_at  timestamptz not null default now()
);

create table if not exists conn.providers (
  code          text primary key,             -- brevo, telegram-bots, yandex-search…
  title         text not null,
  category      text not null,                -- mail | messenger | search | ads | travel | cloud | dev | infra | social | calendar
  transport     text not null default 'direct' check (transport in ('direct', 'vps')),
  check_kind    text not null,                -- http | smtp | ssh | manual
  check_url     text,
  check_hint    text,
  secret_fields text[] not null default '{}',
  notes         text,
  created_at    timestamptz not null default now()
);

create table if not exists conn.connections (
  id             uuid primary key default gen_random_uuid(),
  provider       text not null references conn.providers(code),
  label          text not null,
  scope_kind     text not null default 'common' check (scope_kind in ('common', 'personal')),
  owner_user     text not null default 'owner' references conn.users(id),
  transport      text not null default 'direct' check (transport in ('direct', 'vps')),
  settings       jsonb not null default '{}'::jsonb,
  status         text not null default 'unchecked' check (status in ('unchecked', 'ok', 'fail')),
  last_check_at  timestamptz,
  last_check_note text,
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  unique (provider, label)
);

-- Личное подключение: список пользователей, которым оно доступно.
create table if not exists conn.access (
  connection uuid not null references conn.connections(id) on delete cascade,
  user_id    text not null references conn.users(id),
  primary key (connection, user_id)
);

create table if not exists conn.secrets (
  connection uuid not null references conn.connections(id) on delete cascade,
  name       text not null,
  cipher     text not null,
  hint       text,
  created_at timestamptz not null default now(),
  rotated_at timestamptz,
  primary key (connection, name)
);

create table if not exists conn.checks (
  id         bigserial primary key,
  connection uuid not null references conn.connections(id) on delete cascade,
  at         timestamptz not null default now(),
  ok         boolean not null,
  ms         integer,
  note       text
);

create table if not exists conn.audit (
  id         bigserial primary key,
  at         timestamptz not null default now(),
  actor      text not null,
  action     text not null,
  connection uuid,
  detail     jsonb not null default '{}'::jsonb
);

create index if not exists checks_connection_at on conn.checks (connection, at desc);
create index if not exists audit_at on conn.audit (at desc);
create index if not exists connections_scope on conn.connections (scope_kind, provider);

insert into conn.users (id, title, kind) values ('owner', 'Владелец станции', 'owner')
on conflict (id) do nothing;

-- Публичные роли Supabase не должны видеть схему: доступ только через сервисный путь.
do $$
begin
  if exists (select 1 from pg_roles where rolname = 'anon') then
    execute 'revoke all on schema conn from anon';
  end if;
  if exists (select 1 from pg_roles where rolname = 'authenticated') then
    execute 'revoke all on schema conn from authenticated';
  end if;
end $$;
