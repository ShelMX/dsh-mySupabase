-- Мёртвые ссылки документации: проверено curl -L (код в комментарии) 2026-12-07.
-- Где публичного API для самодельных интеграций нет — коннект помечается
-- available=false: он виден в каталоге, но честно говорит «недоступно».
begin;

alter table conn.providers add column if not exists available boolean not null default true;

update conn.providers set docs_url = 'https://yandex.ru/dev/direct/doc/ru/concepts/overview'
 where code = 'yandex-direct';                                  -- 200

update conn.providers set docs_url = 'https://yandex.ru/dev/disk/api/concepts/about.html'
 where code = 'yandex-disk';                                    -- 200

update conn.providers set docs_url = 'https://yandex.cloud/ru/docs/search-api/'
 where code = 'yandex-search';                                  -- 200; dev/xml отдаёт UNKNOWN_EXCEPTION

update conn.providers set docs_url = 'https://yandex.ru/support/calendar/'
 where code = 'yandex-calendar';                                -- 200; dev/calendar = 404

update conn.providers set docs_url = 'https://yandex.ru/support/mail/mail-clients/others.html'
 where code = 'yandex-mail';                                    -- 200; dev/imap = 404

update conn.providers set docs_url = 'https://support.travelpayouts.com/hc/ru'
 where code = 'travelpayouts';                                  -- за Cloudflare (curl 403), в браузере требует JS

-- Маркет: API есть, но по договору с продавцом (публичный контракт для
-- самодельной интеграции без кабинета не выдаётся) — помечаем доступным,
-- ссылка на партнёрский API.
update conn.providers
   set docs_url = 'https://yandex.ru/dev/market/partner-api/doc/ru/',
       ops_note = 'Методы не объявлены: партнёрский API Маркета выдаётся по договору с продавцом. Без кабинета и договора работают только справочные запросы.'
 where code = 'yandex-market';                                  -- 200

-- Путешествия: публичного API для самодельных интеграций нет.
update conn.providers
   set docs_url = 'https://yandex.ru/support/travel/',
       available = false,
       ops_note = 'Недоступно: публичного API для самодельных интеграций нет, работает только партнёрская программа по договору. Коннект остаётся в каталоге как справка.'
 where code = 'yandex-travel';                                  -- 200

commit;
