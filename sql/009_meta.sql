-- 009: у каждого провайдера — ссылка на документацию API и способ связаться с поддержкой.
-- Смысл: агент, который собирает интеграцию, читает контракт по ссылке, а не догадывается;
-- человек, у которого отвалился доступ, знает, куда идти, не спрашивая агента.
alter table conn.providers add column if not exists docs_url text;
alter table conn.providers add column if not exists support_url text;
alter table conn.providers add column if not exists support_note text;

update conn.providers p set docs_url = v.docs, support_url = v.support, support_note = v.note
from (values
  ('telegram-bots', 'https://core.telegram.org/bots/api', 'https://telegram.org/support', 'в Telegram: @BotFather по вопросам токена, @BotSupport — по сбоям API'),
  ('max-bots', 'https://dev.max.ru/docs-api', 'https://dev.max.ru/', 'dev.max.ru: раздел документации и обращения разработчиков'),
  ('brevo', 'https://developers.brevo.com/', 'https://help.brevo.com/', 'help.brevo.com и чат в кабинете Brevo; по SMTP — support@brevo.com'),
  ('gmail', 'https://developers.google.com/gmail/imap', 'https://support.google.com/mail', 'support.google.com/mail; пароль приложения выдаётся на myaccount.google.com/apppasswords'),
  ('google-workspace', 'https://developers.google.com/workspace', 'https://support.google.com/a', 'Google Workspace Admin Help; по OAuth — console.cloud.google.com → поддержка проекта'),
  ('google-drive', 'https://developers.google.com/drive', 'https://support.google.com/drive', 'support.google.com/drive'),
  ('calendar', 'https://developers.google.com/calendar', 'https://support.google.com/calendar', 'support.google.com/calendar'),
  ('yandex-mail', 'https://yandex.ru/dev/imap/', 'https://yandex.ru/support/mail/', 'Яндекс Справка: Почта; по API — yandex.ru/dev'),
  ('yandex-direct', 'https://yandex.ru/dev/direct/', 'https://yandex.ru/support/direct/', 'Яндекс Справка: Директ; по API — форма в кабинете разработчика'),
  ('yandex-search', 'https://yandex.ru/dev/xml/', 'https://yandex.ru/support/webmaster/', 'Яндекс Вебмастер: поддержка поиска; Wordstat — yandex.ru/dev/wordstat'),
  ('yandex-calendar', 'https://yandex.ru/dev/calendar/', 'https://yandex.ru/support/calendar/', 'Яндекс Справка: Календарь'),
  ('yandex-market', 'https://yandex.ru/dev/market/', 'https://yandex.ru/support/market/', 'Яндекс Справка: Маркет для продавцов'),
  ('yandex-disk', 'https://yandex.ru/dev/disk/', 'https://yandex.ru/support/disk/', 'Яндекс Справка: Диск'),
  ('yandex-travel', 'https://yandex.ru/dev/travel/', 'https://yandex.ru/support/travel/', 'Яндекс Путешествия: партнёрская поддержка'),
  ('cloudflare', 'https://developers.cloudflare.com/api/', 'https://dash.cloudflare.com/?to=/:account/support', 'кнопка Support в дашборде Cloudflare (чат и тикеты)'),
  ('github', 'https://docs.github.com/rest', 'https://support.github.com/', 'support.github.com: тикеты по доступу и токенам'),
  ('travelpayouts', 'https://support.travelpayouts.com/hc/en-us/articles/203955613', 'https://support.travelpayouts.com/', 'support.travelpayouts.com: база знаний и тикеты'),
  ('vk', 'https://dev.vk.com/api', 'https://dev.vk.com/', 'dev.vk.com: документация и обращения'),
  ('vps', 'https://dev.max.ru/docs-api', 'https://dev.max.ru/', 'внутренний узел: вопросы к владельцу станции'),
  ('git', 'https://docs.github.com/rest', 'https://support.github.com/', 'см. провайдер github')
) as v(code, docs, support, note)
where p.code = v.code;

update conn.providers set docs_url = coalesce(docs_url, 'https://' || code || '')
where docs_url is null and is_custom = false;

comment on column conn.providers.docs_url is 'документация API провайдера (URL)';
comment on column conn.providers.support_url is 'где просить помощь (URL)';
comment on column conn.providers.support_note is 'как обращаться в техподдержку словами';
