-- Яндекс.Почта по OAuth: у приложения есть право mail:smtp, значит SMTP логинится
-- XOAUTH2 теми же кредами, что и остальные сервисы (OAUTH_TOKEN + CLIENT_LOGIN).
UPDATE conn.providers
   SET secret_fields = ARRAY['OAUTH_TOKEN','CLIENT_LOGIN'],
       check_kind = 'yandex-mail',
       check_url = 'https://login.yandex.ru/info?format=json',
       check_hint = 'OAuth-токен приложения с правом mail:smtp + логин вида user@yandex.ru',
       notes = 'Проверка: токен у Яндекса, затем SMTP XOAUTH2 на smtp.yandex.ru:465.'
 WHERE code = 'yandex-mail';

SELECT code, secret_fields, check_kind FROM conn.providers WHERE code = 'yandex-mail';
