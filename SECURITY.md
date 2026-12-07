# Security policy

## Reporting

Open a private security advisory on GitHub, or write to the owner address listed
in the repository profile. Do not open a public issue for a vulnerability.

## What is never committed

- Passwords, tokens, API keys, refresh tokens, session cookies.
- `.env`, `*.pem`, `*_key`, `id_rsa*`, `.dsh/.credentials.yaml`.
- Database dumps and logs that may contain personal data.

CI runs a secret scanner over every commit and fails the build on a match. To mark
an intentional example, add the comment `secret-scan: ignore` on the same line.

## Data handling

- The database is single-tenant: one owner, one server, no third-party accounts.
- Connection secrets are encrypted at rest with AES-256-GCM; the key never lives
  in the repository and never leaves the server.
- Studio is bound to localhost and reachable only through a tunnel.
