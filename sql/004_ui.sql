-- UI-поля реестра: описание подключения, отметка использования и свои провайдеры.
alter table conn.connections add column if not exists description text not null default '';
alter table conn.connections add column if not exists last_used_at timestamptz;

alter table conn.providers add column if not exists is_custom boolean not null default false;
-- Своя интеграция: куда стучаться для проверки и каким заголовком.
alter table conn.providers add column if not exists check_url text;
alter table conn.providers add column if not exists check_header text;

create index if not exists connections_provider_idx on conn.connections (provider);
