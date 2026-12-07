-- Gmail без OAuth: пароль приложения Google (IMAP/SMTP). Restricted scope gmail.modify
-- требует CASA-аудита, поэтому для личного аккаунта этот путь дешевле и быстрее.
UPDATE conn.providers SET
  title = 'Gmail (почта)',
  category = 'Почта',
  transport = 'vps',
  secret_fields = ARRAY['GMAIL_LOGIN', 'GMAIL_APP_PASSWORD', 'GOOGLE_REFRESH_TOKEN'],
  check_kind = 'gmail',
  check_url = 'smtp.gmail.com:587',
  check_header = NULL,
  notes = 'Логин и пароль приложения (myaccount.google.com/apppasswords, нужна 2FA). Поле GOOGLE_REFRESH_TOKEN можно оставить пустым — тогда проверка идёт по SMTP; если токен есть, используется OAuth.',
  check_hint = 'SMTP-пароль приложения проверяется входом в smtp.gmail.com:587'
WHERE code = 'gmail';
