-- ============================================================================
-- LTT BD SIMPLE (ELDERLY EDITION) — SUPABASE REALTIME SETUP
-- Paste this entire file into Supabase -> SQL Editor -> New Query -> Run.
-- ============================================================================

-- 1. Live Guests & Latest GPS Locations
CREATE TABLE IF NOT EXISTS public.simple_guests (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  accuracy DOUBLE PRECISION,
  sharing_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  last_seen_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Fast Live Group Chat
CREATE TABLE IF NOT EXISTS public.simple_messages (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  sender_id TEXT NOT NULL,
  sender_name TEXT NOT NULL,
  sender_role TEXT NOT NULL DEFAULT 'guest' CHECK (sender_role IN ('guest', 'admin')),
  message TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Live SOS Emergency Alerts
CREATE TABLE IF NOT EXISTS public.simple_sos (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  guest_id UUID REFERENCES public.simple_guests(id) ON DELETE CASCADE,
  guest_name TEXT NOT NULL,
  note TEXT NOT NULL DEFAULT 'Needs immediate help',
  latitude DOUBLE PRECISION,
  longitude DOUBLE PRECISION,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'acknowledged', 'resolved')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Single-Row Important Tour Info (Hotel, Leader Phone, Meeting Point, Notice)
CREATE TABLE IF NOT EXISTS public.simple_info (
  id TEXT PRIMARY KEY DEFAULT 'main',
  tour_title TEXT NOT NULL DEFAULT 'LTT BD Group Companion',
  leader_name TEXT NOT NULL DEFAULT 'Tour Leader',
  leader_phone TEXT NOT NULL DEFAULT '+8801933128801',
  hotel_name TEXT NOT NULL DEFAULT 'Hotel details coming soon',
  hotel_address TEXT NOT NULL DEFAULT '',
  hotel_phone TEXT NOT NULL DEFAULT '',
  meeting_note TEXT NOT NULL DEFAULT 'Stay together and tap I NEED HELP anytime you need us.',
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

INSERT INTO public.simple_info (id) VALUES ('main') ON CONFLICT (id) DO NOTHING;

-- Enable open access for instant no-password elderly join
-- (Since no passport or sensitive IDs are collected — only first name + live pin)
ALTER TABLE public.simple_guests ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simple_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simple_sos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.simple_info ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "allow_all_guests" ON public.simple_guests;
CREATE POLICY "allow_all_guests" ON public.simple_guests FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_messages" ON public.simple_messages;
CREATE POLICY "allow_all_messages" ON public.simple_messages FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_sos" ON public.simple_sos;
CREATE POLICY "allow_all_sos" ON public.simple_sos FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "allow_all_info" ON public.simple_info;
CREATE POLICY "allow_all_info" ON public.simple_info FOR ALL USING (true) WITH CHECK (true);

GRANT ALL ON TABLE public.simple_guests TO anon, authenticated;
GRANT ALL ON TABLE public.simple_messages TO anon, authenticated;
GRANT ALL ON TABLE public.simple_sos TO anon, authenticated;
GRANT ALL ON TABLE public.simple_info TO anon, authenticated;

-- Turn on Supabase Realtime so map pins, SOS, chat, and info sync in <1 second
DO $$
BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.simple_guests;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.simple_messages;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.simple_sos;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;

DO $$
BEGIN
  ALTER PUBLICATION supabase_realtime ADD TABLE public.simple_info;
EXCEPTION WHEN duplicate_object THEN NULL;
END $$;
