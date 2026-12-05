-- ပါးပါး ❤️ ခလေးလေး Online Sync — Supabase Setup SQL
-- Supabase Dashboard > SQL Editor ထဲသို့ ဤ Code အားလုံးကို Copy Paste ထည့်ပြီး Run နှိပ်ပါ။

-- 1) Couple Room Table (နာမည်၊ နေ့စွဲ၊ Mood, Hug/Kiss/MissYou, Letter, OpenWhen, BucketList, Coupons)
CREATE TABLE IF NOT EXISTS public.couple_rooms (
  room_code TEXT PRIMARY KEY,
  partner_one TEXT NOT NULL DEFAULT 'ပါးပါး',
  partner_two TEXT NOT NULL DEFAULT 'ခလေးလေး',
  partner_one_photo_url TEXT,
  partner_two_photo_url TEXT,
  anniversary_ms BIGINT NOT NULL,
  hug_count INT NOT NULL DEFAULT 0,
  kiss_count INT NOT NULL DEFAULT 0,
  miss_you_count INT NOT NULL DEFAULT 0,
  partner_one_mood TEXT NOT NULL DEFAULT '🥰 ပျော်နေတယ်',
  partner_two_mood TEXT NOT NULL DEFAULT '🥰 ပျော်နေတယ်',
  love_letter TEXT NOT NULL,
  open_when_json JSONB NOT NULL DEFAULT '[]'::jsonb,
  bucket_list_json JSONB NOT NULL DEFAULT '[]'::jsonb,
  redeemed_coupons JSONB NOT NULL DEFAULT '{}'::jsonb,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2) Couple Memories Table (ဓာတ်ပုံနဲ့ အမှတ်တရ Timeline)
CREATE TABLE IF NOT EXISTS public.couple_memories (
  id TEXT PRIMARY KEY,
  room_code TEXT NOT NULL REFERENCES public.couple_rooms(room_code) ON DELETE CASCADE,
  title TEXT NOT NULL,
  date_text TEXT NOT NULL,
  story TEXT NOT NULL,
  emoji TEXT NOT NULL DEFAULT '📸',
  image_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_couple_memories_room ON public.couple_memories(room_code, created_at DESC);

-- 3) Row Level Security (Couple App ဖြစ်တဲ့အတွက် Room Code သိသူချင်း ဖတ်/ရေး ခွင့်ပြုထားပါသည်)
ALTER TABLE public.couple_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.couple_memories ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow couple room access" ON public.couple_rooms;
CREATE POLICY "Allow couple room access"
  ON public.couple_rooms FOR ALL
  USING (true)
  WITH CHECK (true);

DROP POLICY IF EXISTS "Allow couple memories access" ON public.couple_memories;
CREATE POLICY "Allow couple memories access"
  ON public.couple_memories FOR ALL
  USING (true)
  WITH CHECK (true);

-- 4) Realtime Sync ဖွင့်ခြင်း
ALTER TABLE public.couple_rooms REPLICA IDENTITY FULL;
ALTER TABLE public.couple_memories REPLICA IDENTITY FULL;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'couple_rooms'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.couple_rooms;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables
    WHERE pubname = 'supabase_realtime' AND schemaname = 'public' AND tablename = 'couple_memories'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.couple_memories;
  END IF;
END $$;

-- 5) Photo Storage Bucket (Profile Photos & Memory Photos)
INSERT INTO storage.buckets (id, name, public)
VALUES ('love-photos', 'love-photos', true)
ON CONFLICT (id) DO UPDATE SET public = true;

DROP POLICY IF EXISTS "Public read love-photos" ON storage.objects;
CREATE POLICY "Public read love-photos"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'love-photos');

DROP POLICY IF EXISTS "Public insert love-photos" ON storage.objects;
CREATE POLICY "Public insert love-photos"
  ON storage.objects FOR INSERT
  WITH CHECK (bucket_id = 'love-photos');

DROP POLICY IF EXISTS "Public update love-photos" ON storage.objects;
CREATE POLICY "Public update love-photos"
  ON storage.objects FOR UPDATE
  USING (bucket_id = 'love-photos');
