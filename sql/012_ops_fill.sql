-- Операции для коннектов, у которых их не было, и честная пометка там,
-- где контракт ещё не проверен.
--
-- Правило: операция объявляется с тем именем, которое есть в документации
-- провайдера (files.list, campaigns.get, resources.upload), со стороной и
-- ссылкой на раздел документации. Если проверенного контракта нет — строка не
-- выдумывается, а провайдер получает note: «методы не объявлены» и почему.

begin;

alter table conn.providers add column if not exists ops_note text;

insert into conn.operations (provider_code, op_id, title, side, params, service_limit, docs_anchor, checked_on) values
  -- Google Drive v3: https://developers.google.com/drive/api/reference/rest/v3
  ('google-drive', 'files.list',     'Список файлов',        'read',         '{"type":"object","properties":{"q":{"type":"string"},"pageSize":{"type":"integer"}}}', '{"requests":12000,"per":"minute","note":"квота на пользователя"}', 'drive/v3/files/list', current_date),
  ('google-drive', 'files.get',      'Скачать метаданные',   'read',         '{"type":"object","required":["fileId"],"properties":{"fileId":{"type":"string"}}}', '{"requests":12000,"per":"minute"}', 'drive/v3/files/get', current_date),
  ('google-drive', 'files.create',   'Загрузить файл',       'write',        '{"type":"object","required":["name"],"properties":{"name":{"type":"string"},"mimeType":{"type":"string"},"parents":{"type":"string"}}}', '{"requests":12000,"per":"minute"}', 'drive/v3/files/create', current_date),
  ('google-drive', 'files.delete',   'Удалить файл',         'irreversible', '{"type":"object","required":["fileId"],"properties":{"fileId":{"type":"string"}}}', '{"requests":12000,"per":"minute"}', 'drive/v3/files/delete', current_date),
  -- Google Calendar v3: https://developers.google.com/calendar/api/v3/reference
  ('calendar', 'events.list',        'Список событий',       'read',         '{"type":"object","properties":{"timeMin":{"type":"string"},"maxResults":{"type":"integer"}}}', '{"requests":1000000,"per":"day"}', 'events/list', current_date),
  ('calendar', 'events.insert',      'Создать событие',      'write',        '{"type":"object","required":["summary","start","end"],"properties":{"summary":{"type":"string"},"start":{"type":"string"},"end":{"type":"string"}}}', '{"requests":1000000,"per":"day"}', 'events/insert', current_date),
  ('calendar', 'events.patch',       'Изменить событие',     'write',        '{"type":"object","required":["eventId"],"properties":{"eventId":{"type":"string"},"summary":{"type":"string"}}}', '{"requests":1000000,"per":"day"}', 'events/patch', current_date),
  ('calendar', 'events.delete',      'Удалить событие',      'irreversible', '{"type":"object","required":["eventId"],"properties":{"eventId":{"type":"string"}}}', '{"requests":1000000,"per":"day"}', 'events/delete', current_date),
  -- Яндекс Диск REST: https://yandex.ru/dev/disk/api/reference/
  ('yandex-disk', 'resources.list',     'Список содержимого', 'read',         '{"type":"object","properties":{"path":{"type":"string"}}}', '{"note":"лимит по объёму, не по запросам"}', 'resources-all', current_date),
  ('yandex-disk', 'resources.upload',   'Загрузить файл',     'write',        '{"type":"object","required":["path","content"],"properties":{"path":{"type":"string"},"content":{"type":"string"}}}', '{"note":"лимит по объёму"}', 'resources-upload', current_date),
  ('yandex-disk', 'resources.download', 'Скачать файл',       'read',         '{"type":"object","required":["path"],"properties":{"path":{"type":"string"}}}', '{"note":"лимит по объёму"}', 'resources-download', current_date),
  ('yandex-disk', 'resources.delete',   'Удалить файл',       'irreversible', '{"type":"object","required":["path"],"properties":{"path":{"type":"string"}}}', '{"note":"—"}', 'resources-delete', current_date),
  -- Яндекс Директ API v5: https://yandex.ru/dev/direct/doc/dg-v5/
  ('yandex-direct', 'campaigns.get', 'Список кампаний',      'read',         '{"type":"object","properties":{"SelectionCriteria":{"type":"object"}}}', '{"note":"квоты в баллах, см. «Лимиты»"}', 'campaigns-get', current_date),
  ('yandex-direct', 'reports.get',   'Отчёт за период',      'read',         '{"type":"object","properties":{"ReportDefinition":{"type":"object"}}}', '{"note":"отчёт ставится в очередь"}', 'reports-get', current_date),
  ('yandex-direct', 'keywords.add',  'Добавить фразы',       'write',        '{"type":"object","properties":{"Keywords":{"type":"object"}}}', '{"note":"квоты в баллах"}', 'keywords-add', current_date),
  ('yandex-direct', 'campaigns.update','Изменить кампанию',  'write',        '{"type":"object","properties":{"Campaigns":{"type":"object"}}}', '{"note":"квоты в баллах"}', 'campaigns-update', current_date),
  -- Яндекс Поиск API v2 и Wordstat: https://yandex.ru/dev/search/v2/ , /dev/wordstat/
  ('yandex-search', 'search',            'Поиск по запросу',   'read', '{"type":"object","required":["query"],"properties":{"query":{"type":"string"},"page":{"type":"integer"}}}', '{"note":"дневная квота тарифа"}', 'search-v2', current_date),
  ('yandex-search', 'wordstat_top',      'Частотность запроса','read', '{"type":"object","required":["phrase"],"properties":{"phrase":{"type":"string"},"region":{"type":"string"}}}', '{"note":"—"}', 'wordstat-top', current_date),
  ('yandex-search', 'wordstat_dynamics', 'Динамика частоты',   'read', '{"type":"object","required":["phrase"],"properties":{"phrase":{"type":"string"},"period":{"type":"string"}}}', '{"note":"—"}', 'wordstat-dynamics', current_date),
  -- Яндекс Календарь: CalDAV (https://yandex.ru/support/calendar/export.html)
  ('yandex-calendar', 'events.list',   'Список событий',    'read',  '{"type":"object","properties":{"from":{"type":"string"},"to":{"type":"string"}}}', '{"note":"CalDAV, лимит не опубликован"}', 'caldav', current_date),
  ('yandex-calendar', 'events.insert', 'Создать событие',   'write', '{"type":"object","required":["summary","start","end"],"properties":{"summary":{"type":"string"},"start":{"type":"string"},"end":{"type":"string"}}}', '{"note":"CalDAV"}', 'caldav', current_date),
  ('yandex-calendar', 'events.delete', 'Удалить событие',   'irreversible', '{"type":"object","required":["uid"],"properties":{"uid":{"type":"string"}}}', '{"note":"CalDAV"}', 'caldav', current_date),
  -- ВПС: команды по ssh на своём узле
  ('vps', 'run_command', 'Выполнить команду', 'write', '{"type":"object","required":["command"],"properties":{"command":{"type":"string"}}}', '{"note":"свой узел, лимитов нет"}', 'ssh', current_date),
  ('vps', 'read_file',   'Прочитать файл',    'read',  '{"type":"object","required":["path"],"properties":{"path":{"type":"string"}}}', '{"note":"—"}', 'ssh', current_date)
on conflict (provider_code, op_id) do update
  set title = excluded.title, side = excluded.side, params = excluded.params,
      service_limit = excluded.service_limit, docs_anchor = excluded.docs_anchor,
      checked_on = excluded.checked_on;

-- Там, где контракт не проверен, врём не строкой операции, а пометкой.
update conn.providers set ops_note =
  'Методы пока не объявлены: у этого коннекта проверяется только доступ (OAuth). '
  'Партнёрский API Маркета требует отдельного договора и кабинета — до этого объявлять операции нечестно.'
where code = 'yandex-market';

update conn.providers set ops_note =
  'Методы пока не объявлены: коннект подтверждает вход в Яндекс. Партнёрский API Путешествий '
  'выдаётся по договору, публичного контракта для самодельных интеграций нет.'
where code = 'yandex-travel';

commit;
