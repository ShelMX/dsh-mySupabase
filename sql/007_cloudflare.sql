-- Cloudflare: токен API для Pages и DNS. Нужен, чтобы вести домены и сайты из панели.
INSERT INTO conn.providers (code, title, category, transport, secret_fields, check_kind, check_url, check_hint, notes)
VALUES ('cloudflare', 'Cloudflare (домены, Pages, DNS)', 'developer', 'direct',
        ARRAY['CF_API_TOKEN'], 'cloudflare', 'https://api.cloudflare.com/client/v4/user/tokens/verify',
        'API-токен с правами Account → Cloudflare Pages → Edit, Zone → DNS → Edit, Zone → Zone → Read',
        'Проверка: /user/tokens/verify. Токен выпускается в профиле Cloudflare → API Tokens → Create token.')
ON CONFLICT (code) DO UPDATE
   SET title = EXCLUDED.title,
       secret_fields = EXCLUDED.secret_fields,
       check_kind = EXCLUDED.check_kind,
       check_url = EXCLUDED.check_url,
       check_hint = EXCLUDED.check_hint,
       notes = EXCLUDED.notes;

SELECT code, array_to_string(secret_fields, ',') AS fields, check_kind FROM conn.providers WHERE code = 'cloudflare';
