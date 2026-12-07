-- Один набор кредов на все гугловые сервисы + проверка MAX.
insert into conn.providers (code, title, category, transport, secret_fields, check_kind, notes)
values (
  'google-workspace',
  'Google: почта, Диск, Календарь, Контакты, YouTube',
  'google',
  'vps',
  array['GOOGLE_CLIENT_ID','GOOGLE_CLIENT_SECRET','GOOGLE_REFRESH_TOKEN'],
  'google',
  'Один OAuth-клиент типа Desktop на все сервисы. Refresh-токен выпускается после публикации приложения: в статусе Testing он живёт 7 дней. Проверка — обмен refresh-токена на access-токен.'
)
on conflict (code) do update set
  title = excluded.title,
  secret_fields = excluded.secret_fields,
  check_kind = excluded.check_kind,
  notes = excluded.notes;

update conn.providers set check_kind = 'google', transport = 'vps',
  secret_fields = array['GOOGLE_CLIENT_ID','GOOGLE_CLIENT_SECRET','GOOGLE_REFRESH_TOKEN'],
  notes = 'Креды общие с google-workspace: отдельное подключение нужно, только если у сервиса своя учётка.'
where code in ('gmail','google-drive','calendar');

update conn.providers set check_kind = 'max',
  notes = 'MAX Bot API: GET /me с заголовком Authorization: {BOT_TOKEN}. Работает напрямую с RTX.'
where code = 'max-bots';
