-- MAX Bot API: полный набор операций по https://dev.max.ru/docs-api/methods/
-- Хост: platform-api2.max.ru (старый platform-api.max.ru — фолбек; для нового
-- нужен корневой сертификат Минцифры, он лежит в /home/user/conn/russian_trusted_root_ca.pem).
begin;

alter table conn.providers add column if not exists capabilities jsonb not null default '{}'::jsonb;

update conn.providers
   set docs_url = 'https://dev.max.ru/docs-api',
       support_url = 'https://dev.max.ru/help/',
       notes = 'Полный бот-API MAX. Токен — в поле BOT_TOKEN. Хост platform-api2.max.ru '
               'требует корневой сертификат Минцифры (уже установлен в коннекте).',
       capabilities = coalesce(capabilities, '{}'::jsonb) || jsonb_build_object(
         'text', true, 'format', 'markdown', 'images', true, 'files', true,
         'stickers', true, 'gif', true, 'audio', false, 'voice', false,
         'replies', true, 'keyboard', true, 'channels', true)
 where code = 'max-bots';

-- Полная матрица: чтение, отправка, управление чатом, подписки.
insert into conn.operations (provider_code, op_id, title, side, params, service_limit, docs_anchor, checked_on) values
 ('max-bots','get_me',            'Информация о боте',            'read','{}','{"note":"—"}','methods/GET/me', current_date),
 ('max-bots','get_updates',       'Новые события (long polling)', 'read','{"type":"object","properties":{"marker":{"type":"integer"},"timeout":{"type":"integer"},"limit":{"type":"integer"},"types":{"type":"string"}}}','{"note":"long polling, timeout ≤ 90 с"}','methods/GET/updates', current_date),
 ('max-bots','get_messages',      'История сообщений',            'read','{"type":"object","properties":{"chat_id":{"type":"integer"},"count":{"type":"integer"},"from":{"type":"integer"},"to":{"type":"integer"}}}','{"note":"—"}','methods/GET/messages', current_date),
 ('max-bots','get_message',       'Одно сообщение по id',         'read','{"type":"object","required":["message_id"],"properties":{"message_id":{"type":"string"}}}','{"note":"—"}','methods/GET/messages/-messageId-', current_date),
 ('max-bots','get_chat',          'Информация о чате',            'read','{"type":"object","required":["chat_id"],"properties":{"chat_id":{"type":"integer"}}}','{"note":"—"}','methods/GET/chats/-chatId-', current_date),
 ('max-bots','get_chat_members',  'Участники чата',               'read','{"type":"object","required":["chat_id"],"properties":{"chat_id":{"type":"integer"},"count":{"type":"integer"}}}','{"note":"—"}','methods/GET/chats/-chatId-/members', current_date),
 ('max-bots','get_chat_admins',   'Администраторы чата',          'read','{"type":"object","required":["chat_id"],"properties":{"chat_id":{"type":"integer"}}}','{"note":"—"}','methods/GET/chats/-chatId-/members/admins', current_date),
 ('max-bots','get_subscriptions', 'Подписки на webhook',          'read','{}','{"note":"—"}','methods/GET/subscriptions', current_date),
 ('max-bots','send_message',      'Отправить текст',              'write','{"type":"object","required":["chat_id","text"],"properties":{"chat_id":{"type":"integer"},"text":{"type":"string"},"format":{"type":"string"},"reply_to":{"type":"string"},"notify":{"type":"boolean"}}}','{"note":"format: markdown или html; reply_to — id сообщения"}','methods/POST/messages', current_date),
 ('max-bots','send_media',        'Отправить изображение/файл',   'write','{"type":"object","required":["chat_id","path"],"properties":{"chat_id":{"type":"integer"},"path":{"type":"string"},"type":{"type":"string"},"caption":{"type":"string"}}}','{"note":"type: image, file, audio, video; два шага: uploads + messages"}','methods/POST/uploads', current_date),
 ('max-bots','edit_message',      'Изменить сообщение',           'write','{"type":"object","required":["message_id","text"],"properties":{"message_id":{"type":"string"},"text":{"type":"string"},"format":{"type":"string"}}}','{"note":"—"}','methods/PUT/messages', current_date),
 ('max-bots','send_action',       'Действие бота (печатает…)',    'write','{"type":"object","required":["chat_id"],"properties":{"chat_id":{"type":"integer"},"action":{"type":"string"}}}','{"note":"typing_on, sending_photo, sending_video, sending_file"}','methods/POST/chats/-chatId-/actions', current_date),
 ('max-bots','answer_callback',   'Ответ на нажатие кнопки',      'write','{"type":"object","required":["callback_id"],"properties":{"callback_id":{"type":"string"},"notification":{"type":"string"}}}','{"note":"—"}','methods/POST/answers', current_date),
 ('max-bots','set_commands',      'Меню команд бота',             'write','{"type":"object","required":["commands"],"properties":{"commands":{"type":"array"}}}','{"note":"до 32 команд"}','methods/PATCH/me/commands', current_date),
 ('max-bots','pin_message',       'Закрепить сообщение',          'write','{"type":"object","required":["chat_id","message_id"],"properties":{"chat_id":{"type":"integer"},"message_id":{"type":"string"},"notify":{"type":"boolean"}}}','{"note":"только в чатах, где бот админ"}','methods/PUT/chats/-chatId-/pin', current_date),
 ('max-bots','subscribe',         'Подписка на события (webhook)', 'write','{"type":"object","required":["url"],"properties":{"url":{"type":"string"},"update_types":{"type":"array"},"secret":{"type":"string"}}}','{"note":"иначе — long polling get_updates"}','methods/POST/subscriptions', current_date),
 ('max-bots','delete_message',    'Удалить сообщение',            'irreversible','{"type":"object","required":["message_id"],"properties":{"message_id":{"type":"string"}}}','{"note":"необратимо"}','methods/DELETE/messages', current_date),
 ('max-bots','unsubscribe',       'Отписка от webhook',           'irreversible','{"type":"object","required":["url"],"properties":{"url":{"type":"string"}}}','{"note":"—"}','methods/DELETE/subscriptions', current_date),
 ('max-bots','remove_member',     'Удалить участника из чата',    'irreversible','{"type":"object","required":["chat_id","user_id"],"properties":{"chat_id":{"type":"integer"},"user_id":{"type":"integer"}}}','{"note":"нужны права админа"}','methods/DELETE/chats/-chatId-/members', current_date),
 ('max-bots','leave_chat',        'Бот выходит из чата',          'irreversible','{"type":"object","required":["chat_id"],"properties":{"chat_id":{"type":"integer"}}}','{"note":"—"}','methods/DELETE/chats/-chatId-/members/me', current_date),
 ('max-bots','get_video',         'Информация о видео/аудио',     'read','{"type":"object","required":["video_token"],"properties":{"video_token":{"type":"string"}}}','{"note":"—"}','methods/GET/videos/-videoToken-', current_date)
on conflict (provider_code, op_id) do update
  set title=excluded.title, side=excluded.side, params=excluded.params,
      service_limit=excluded.service_limit, docs_anchor=excluded.docs_anchor,
      checked_on=excluded.checked_on;

-- Белый список: бот отвечает только тем, кого владелец внёс руками.
create table if not exists conn.allowlist (
  connection  uuid not null references conn.connections (id) on delete cascade,
  user_id     bigint not null,
  username    text,
  display_name text,
  note        text,
  added_at    timestamptz not null default now(),
  primary key (connection, user_id)
);

do $$
begin
  if exists (select 1 from pg_roles where rolname = 'authenticator') then
    grant select, insert, update, delete on conn.allowlist to authenticated;
  end if;
  if exists (select 1 from pg_roles where rolname = 'service_role') then
    grant all on conn.allowlist to service_role;
  end if;
end $$;

commit;
