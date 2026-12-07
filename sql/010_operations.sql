-- 010: операции провайдеров — что именно разрешено вызывать, какой стороной и с каким лимитом.
-- Смысл: агент не «делает запрос к API», а просит операцию из списка. Тогда лимит,
-- подтверждение и журнал опираются на объявленный контракт, а не на догадку.
create table if not exists conn.operations (
  provider_code text not null references conn.providers(code) on delete cascade,
  op_id         text not null,
  title         text not null,
  side          text not null check (side in ('read','write','irreversible')),
  params        jsonb not null default '{}'::jsonb,
  service_limit jsonb not null default '{}'::jsonb,
  docs_anchor   text,
  checked_on    date,
  primary key (provider_code, op_id)
);

comment on column conn.operations.side is 'read — без следов; write — меняет данные; irreversible — видно снаружи (письмо, пост, публикация)';
comment on column conn.operations.service_limit is 'лимит сервиса из документации: {requests, per, checked}';

insert into conn.operations (provider_code, op_id, title, side, params, service_limit, docs_anchor, checked_on) values
  ('telegram-bots','get_me','Кто я (бот)','read','{"type":"object","properties":{}}','{"requests":30,"per":"second","burst":20}','https://core.telegram.org/bots/api#getme','2026-12-07'),
  ('telegram-bots','get_updates','Прочитать обновления','read','{"type":"object","properties":{"limit":{"type":"integer","maximum":100}}}','{"requests":30,"per":"second"}','https://core.telegram.org/bots/api#getupdates','2026-12-07'),
  ('telegram-bots','send_message','Отправить сообщение','write','{"type":"object","properties":{"chat_id":{"type":"string"},"text":{"type":"string"}},"required":["chat_id","text"]}','{"requests":30,"per":"second"}','https://core.telegram.org/bots/api#sendmessage','2026-12-07'),
  ('telegram-bots','send_document','Отправить файл','write','{"type":"object","properties":{"chat_id":{"type":"string"},"path":{"type":"string"}},"required":["chat_id","path"]}','{"requests":30,"per":"second"}','https://core.telegram.org/bots/api#senddocument','2026-12-07'),
  ('max-bots','get_me','Кто я (бот)','read','{"type":"object","properties":{}}','{"requests":10,"per":"second"}','https://dev.max.ru/docs-api','2026-12-07'),
  ('max-bots','send_message','Отправить сообщение','write','{"type":"object","properties":{"user_id":{"type":"string"},"text":{"type":"string"}},"required":["text"]}','{"requests":10,"per":"second"}','https://dev.max.ru/docs-api','2026-12-07'),
  ('brevo','get_account','Состояние аккаунта','read','{"type":"object","properties":{}}','{"requests":60,"per":"minute"}','https://developers.brevo.com/reference/getaccount','2026-12-07'),
  ('brevo','send_email','Отправить письмо','irreversible','{"type":"object","properties":{"to":{"type":"string"},"subject":{"type":"string"},"html":{"type":"string"}},"required":["to","subject","html"]}','{"requests":300,"per":"day","tier":"free"}','https://developers.brevo.com/reference/sendtransacemail','2026-12-07'),
  ('gmail','list_messages','Прочитать письма','read','{"type":"object","properties":{"query":{"type":"string"},"limit":{"type":"integer","maximum":500}}}','{"requests":250,"per":"day"}','https://developers.google.com/gmail/imap','2026-12-07'),
  ('gmail','send_message','Отправить письмо','irreversible','{"type":"object","properties":{"to":{"type":"string"},"subject":{"type":"string"},"text":{"type":"string"}},"required":["to","subject","text"]}','{"messages":500,"per":"day"}','https://support.google.com/mail/answer/7126229','2026-12-07'),
  ('yandex-mail','list_messages','Прочитать письма','read','{"type":"object","properties":{"query":{"type":"string"},"limit":{"type":"integer","maximum":500}}}','{"requests":100,"per":"hour"}','https://yandex.ru/dev/imap/','2026-12-07'),
  ('yandex-mail','send_message','Отправить письмо','irreversible','{"type":"object","properties":{"to":{"type":"string"},"subject":{"type":"string"},"text":{"type":"string"}},"required":["to","subject","text"]}','{"messages":500,"per":"day"}','https://yandex.ru/support/mail/','2026-12-07'),
  ('cloudflare','list_dns','Список DNS-записей','read','{"type":"object","properties":{"zone_id":{"type":"string"}},"required":["zone_id"]}','{"requests":1200,"per":"5 minutes"}','https://developers.cloudflare.com/api/resources/dns/','2026-12-07'),
  ('cloudflare','upsert_dns','Создать или изменить DNS-запись','write','{"type":"object","properties":{"zone_id":{"type":"string"},"name":{"type":"string"},"type":{"type":"string"},"content":{"type":"string"}},"required":["zone_id","name","type","content"]}','{"requests":1200,"per":"5 minutes"}','https://developers.cloudflare.com/api/resources/dns/','2026-12-07'),
  ('cloudflare','purge_cache','Сбросить кеш зоны','irreversible','{"type":"object","properties":{"zone_id":{"type":"string"}},"required":["zone_id"]}','{"requests":1000,"per":"day"}','https://developers.cloudflare.com/api/resources/cache/','2026-12-07'),
  ('github','list_repos','Список репозиториев','read','{"type":"object","properties":{"owner":{"type":"string"}}}','{"requests":5000,"per":"hour","authenticated":true}','https://docs.github.com/rest/repos/repos','2026-12-07'),
  ('github','create_repo','Создать репозиторий','write','{"type":"object","properties":{"name":{"type":"string"},"private":{"type":"boolean"}},"required":["name"]}','{"requests":5000,"per":"hour"}','https://docs.github.com/rest/repos/repos#create-a-repository-for-the-authenticated-user','2026-12-07'),
  ('github','push','Отправить коммиты','write','{"type":"object","properties":{"repo":{"type":"string"},"branch":{"type":"string"}},"required":["repo"]}','{"requests":5000,"per":"hour"}','https://docs.github.com/rest','2026-12-07'),
  ('github','create_release','Опубликовать релиз','irreversible','{"type":"object","properties":{"repo":{"type":"string"},"tag":{"type":"string"},"name":{"type":"string"},"body":{"type":"string"}},"required":["repo","tag"]}','{"requests":5000,"per":"hour"}','https://docs.github.com/rest/releases/releases','2026-12-07'),
  ('google-workspace','token_health','Проверить OAuth-токен','read','{"type":"object","properties":{}}','{"requests":100,"per":"minute"}','https://developers.google.com/identity/protocols/oauth2','2026-12-07'),
  ('google-workspace','gmail_list','Прочитать письма','read','{"type":"object","properties":{"query":{"type":"string"},"limit":{"type":"integer"}}}','{"requests":250,"per":"day","quota":"user"}','https://developers.google.com/gmail/api','2026-12-07'),
  ('google-workspace','gmail_send','Отправить письмо','irreversible','{"type":"object","properties":{"to":{"type":"string"},"subject":{"type":"string"},"text":{"type":"string"}},"required":["to","subject","text"]}','{"requests":250,"per":"day","quota":"user"}','https://developers.google.com/gmail/api/reference/rest','2026-12-07'),
  ('google-workspace','drive_list','Список файлов Диска','read','{"type":"object","properties":{"query":{"type":"string"},"limit":{"type":"integer"}}}','{"requests":1000,"per":"100 seconds"}','https://developers.google.com/drive/api','2026-12-07'),
  ('google-workspace','calendar_list','События календаря','read','{"type":"object","properties":{"from":{"type":"string"},"to":{"type":"string"}}}','{"requests":1000,"per":"100 seconds"}','https://developers.google.com/calendar/api','2026-12-07'),
  ('travelpayouts','search_flights','Поиск билетов','read','{"type":"object","properties":{"origin":{"type":"string"},"destination":{"type":"string"},"month":{"type":"string"}}}','{"requests":600,"per":"hour"}','https://support.travelpayouts.com/hc/en-us/articles/203955613','2026-12-07'),
  ('vk','post_wall','Опубликовать запись','irreversible','{"type":"object","properties":{"text":{"type":"string"}},"required":["text"]}','{"requests":50,"per":"day"}','https://dev.vk.com/method/wall.post','2026-12-07')
on conflict (provider_code, op_id) do update
  set title = excluded.title, side = excluded.side, params = excluded.params,
      service_limit = excluded.service_limit, docs_anchor = excluded.docs_anchor,
      checked_on = excluded.checked_on;

-- Журнал вызовов: одна строка на вызов, без значений секретов.
create table if not exists conn.calls (
  id            bigserial primary key,
  connection_id uuid references conn.connections(id) on delete set null,
  provider_code text,
  op_id         text,
  side          text,
  status        text not null check (status in ('ok','error','denied','approval_required','pending')),
  code          text,
  request_id    text,
  origin        text,
  actor         text,
  ms            integer,
  created_at    timestamptz not null default now()
);
create index if not exists calls_recent on conn.calls (created_at desc);
create index if not exists calls_by_connection on conn.calls (connection_id, created_at desc);
comment on table conn.calls is 'каждый вызов операции: чем кончился, сколько шёл, из какого канала';
