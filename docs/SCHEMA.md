# Schema reference

Migrations live in `sql/` and are applied in numeric order. Every file is
idempotent: it uses `if not exists` and `on conflict do nothing` so a re-run is
safe.

| File | Creates |
|---|---|
| `001_schema.sql` | schemas `conn`, `jobs`, `ui`, `logs`; `conn.providers`, `conn.connections`, `conn.connection_fields` |
| `002_providers.sql` | provider catalogue rows (telegram, max, brevo, yandex, cloudflare, travelpayouts, google) |
| `003_google_max.sql` | Google and MAX provider definitions with their field lists |
| `004_ui.sql` | `ui.provider_catalog`, `ui.connector_page` |
| `005_yandex.sql` | Yandex Direct and Yandex Search providers |
| `006_yandex_mail.sql` | Yandex Mail provider (`IMAP` + app password) |
| `007_cloudflare.sql` | Cloudflare provider (`DNS edit`, `zone read`) |
| `008_gmail.sql` | Gmail provider (`IMAP` login + app password, optional refresh token) |

## Conventions

- A provider is a code (`telegram`, `gmail`), a display name, a kind
  (`channel`, `mail`, `api`, `cloud`), a transport (`direct` or `vps`) and a list
  of fields with `secret` and `required` flags.
- A connection is one provider plus filled fields, an owner subject, an access
  mode (`personal`, `common`), and verification state (`ok`, `failed`, `never`).
- Secrets are stored as ciphertext (`enc:v1:key:iv:tag:data`), never as plain
  text; `connctl` is the only writer and reader.
