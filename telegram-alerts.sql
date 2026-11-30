-- ============================================================================
-- LTT BD SIMPLE — 100% FREE REAL-TIME TELEGRAM ALERTS (Supabase pg_net)
-- ============================================================================
-- HOW TO SET UP (2 MINUTES, $0/MONTH):
-- 1. Open Telegram, search @BotFather -> send /newbot -> copy the BOT TOKEN.
-- 2. Open your new bot in Telegram and tap START once.
-- 3. Search @userinfobot on Telegram -> tap START -> copy your numeric Chat ID.
-- 4. Replace PASTE_BOT_TOKEN_HERE and PASTE_CHAT_ID_HERE below.
-- 5. Paste this whole file into Supabase -> SQL Editor -> New Query -> Run.
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS pg_net WITH SCHEMA extensions;

CREATE OR REPLACE FUNCTION public.ltt_notify_telegram(alert_text TEXT)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  bot_token TEXT := '9032109496:AAFh04d9dr0LTaeYVA94ZbwLKofwaYIn6Vc';
  chat_id   TEXT := '1339324973';
BEGIN
  IF bot_token = 'PASTE_BOT_TOKEN_HERE' OR chat_id = 'PASTE_CHAT_ID_HERE' THEN
    RETURN;
  END IF;

  PERFORM net.http_post(
    url := 'https://api.telegram.org/bot' || bot_token || '/sendMessage',
    headers := '{"Content-Type": "application/json"}'::jsonb,
    body := jsonb_build_object(
      'chat_id', chat_id,
      'text', alert_text,
      'disable_web_page_preview', false
    )
  );
END;
$$;

-- 1) Notify when a new guest joins
CREATE OR REPLACE FUNCTION public.trg_tg_guest_joined()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  PERFORM public.ltt_notify_telegram(
    '👋 Guest Joined LTT BD' || E'\n' ||
    'Name: ' || COALESCE(NEW.name, 'Guest')
  );
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tg_notify_guest_joined ON public.simple_guests;
CREATE TRIGGER tg_notify_guest_joined
AFTER INSERT ON public.simple_guests
FOR EACH ROW EXECUTE FUNCTION public.trg_tg_guest_joined();

-- 2) Notify when a guest sends an SOS (with direct Google Maps link)
CREATE OR REPLACE FUNCTION public.trg_tg_sos_alert()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  map_line TEXT := '';
BEGIN
  IF NEW.latitude IS NOT NULL AND NEW.longitude IS NOT NULL THEN
    map_line := E'\n📍 Map: https://www.google.com/maps?q=' || NEW.latitude::TEXT || ',' || NEW.longitude::TEXT;
  END IF;

  PERFORM public.ltt_notify_telegram(
    '🚨 SOS ALERT — LTT BD' || E'\n' ||
    'Guest: ' || COALESCE(NEW.guest_name, 'Guest') || E'\n' ||
    'Note: ' || COALESCE(NEW.note, 'Requested immediate help') ||
    map_line
  );
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tg_notify_sos_insert ON public.simple_sos;
CREATE TRIGGER tg_notify_sos_insert
AFTER INSERT ON public.simple_sos
FOR EACH ROW EXECUTE FUNCTION public.trg_tg_sos_alert();

-- 3) Notify when an SOS is acknowledged or resolved
CREATE OR REPLACE FUNCTION public.trg_tg_sos_status()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  IF NEW.status IS DISTINCT FROM OLD.status THEN
    PERFORM public.ltt_notify_telegram(
      CASE WHEN NEW.status = 'resolved' THEN '✅ SOS RESOLVED' ELSE '🟡 SOS ACKNOWLEDGED' END ||
      E'\nGuest: ' || COALESCE(NEW.guest_name, 'Guest')
    );
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tg_notify_sos_update ON public.simple_sos;
CREATE TRIGGER tg_notify_sos_update
AFTER UPDATE ON public.simple_sos
FOR EACH ROW EXECUTE FUNCTION public.trg_tg_sos_status();

-- 4) Notify when a guest texts in chat (skips sos-* log rows so SOS does not double-ping)
CREATE OR REPLACE FUNCTION public.trg_tg_guest_message()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  IF NEW.sender_role = 'guest' AND COALESCE(NEW.sender_id, '') NOT LIKE 'sos-%' THEN
    PERFORM public.ltt_notify_telegram(
      '💬 New Guest Message' || E'\n' ||
      COALESCE(NEW.sender_name, 'Guest') || ': ' || COALESCE(NEW.message, '')
    );
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS tg_notify_guest_message ON public.simple_messages;
CREATE TRIGGER tg_notify_guest_message
AFTER INSERT ON public.simple_messages
FOR EACH ROW EXECUTE FUNCTION public.trg_tg_guest_message();
