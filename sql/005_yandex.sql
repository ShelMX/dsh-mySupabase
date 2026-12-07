-- Яндекс: у почты, Директа, Путешествий, Маркета и Календаря один и тот же способ входа —
-- OAuth-токен по client_id и логин аккаунта. Проверка у всех одна: login.yandex.ru/info.
INSERT INTO conn.providers (code, title, category, transport, secret_fields, check_url, check_hint, notes, is_custom, check_kind)
VALUES
  ('yandex-travel', 'Яндекс Путешествия', 'travel', 'direct',
   ARRAY['OAUTH_TOKEN','CLIENT_LOGIN'], 'https://login.yandex.ru/info?format=json',
   'OAuth-токен из https://oauth.yandex.ru/authorize?response_type=token&client_id=<ClientID>',
   'Проверка одна на все сервисы Яндекса: токен + логин.', false, 'yandex'),
  ('yandex-market', 'Яндекс Маркет (API)', 'market', 'direct',
   ARRAY['OAUTH_TOKEN','CLIENT_LOGIN'], 'https://login.yandex.ru/info?format=json',
   'Тот же OAuth-токен, отдельное приложение в Яндекс ID не обязательно',
   'Токен проверяется тем же запросом к login.yandex.ru.', false, 'yandex'),
  ('yandex-calendar', 'Яндекс Календарь', 'calendar', 'direct',
   ARRAY['OAUTH_TOKEN','CLIENT_LOGIN'], 'https://login.yandex.ru/info?format=json',
   'OAuth-токен приложения Яндекс ID с доступом к календарю',
   'CalDAV-адрес: https://caldav.yandex.ru/ (логин + пароль приложения для CalDAV).', false, 'yandex')
ON CONFLICT (code) DO UPDATE SET
  title = EXCLUDED.title, category = EXCLUDED.category, transport = EXCLUDED.transport,
  secret_fields = EXCLUDED.secret_fields, check_url = EXCLUDED.check_url,
  check_hint = EXCLUDED.check_hint, notes = EXCLUDED.notes, is_custom = EXCLUDED.is_custom;

-- Подсказки по уже заведённым подключениям: что именно вводить.
UPDATE conn.providers SET check_url = 'https://login.yandex.ru/info?format=json',
  check_hint = 'OAuth-токен: https://oauth.yandex.ru/authorize?response_type=token&client_id=<ClientID>'
WHERE code IN ('yandex-direct','yandex-mail','yandex-disk');

SELECT code FROM conn.providers WHERE code LIKE 'yandex%' ORDER BY code;
