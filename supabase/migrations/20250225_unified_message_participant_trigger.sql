-- =============================================================================
-- Unified Fix: رسائل المستخدمين + الأدمن تُحفظ بشكل صحيح
-- =============================================================================
-- chat_participants هو المصدر الوحيد لأعضاء الغرفة
-- يغطي: Support Chat + Admin + Diver + Tourist
-- دعم sender_user_id و sender_id (COALESCE)
--
-- HOW TO RUN:
-- 1. Open Supabase Dashboard → SQL Editor
-- 2. Paste this entire file
-- 3. Click "Run"
-- =============================================================================

-- Step 1: Drop existing triggers on messages
DO $$
DECLARE
  r RECORD;
BEGIN
  FOR r IN (
    SELECT tgname
    FROM pg_trigger
    WHERE tgrelid = 'public.messages'::regclass
      AND NOT tgisinternal
  ) LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON public.messages', r.tgname);
    RAISE NOTICE 'Dropped trigger: %', r.tgname;
  END LOOP;
END $$;

-- Step 2: Create unified validation function
-- chat_participants هو المصدر الحقيقي لأعضاء الغرفة - يغطي Support Chat + Admin + Diver + Tourist
CREATE OR REPLACE FUNCTION public.check_message_sender_is_participant()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_sender_id uuid;
  v_is_participant boolean;
BEGIN
  v_sender_id := COALESCE(NEW.sender_user_id, NEW.sender_id);

  -- فحص chat_participants فقط (المصدر الوحيد لأعضاء الغرفة)
  SELECT EXISTS (
    SELECT 1 FROM public.chat_participants
    WHERE chat_id = NEW.chat_id AND user_id = v_sender_id
  ) INTO v_is_participant;

  IF v_is_participant THEN
    RETURN NEW;
  END IF;

  RAISE EXCEPTION 'Sender is not a participant in this chat'
    USING ERRCODE = 'P0001';
END;
$$;

-- Step 3: Create the trigger
CREATE TRIGGER check_message_sender_trigger
  BEFORE INSERT ON public.messages
  FOR EACH ROW
  EXECUTE FUNCTION public.check_message_sender_is_participant();

-- Step 4: Grant execute
GRANT EXECUTE ON FUNCTION public.check_message_sender_is_participant() TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_message_sender_is_participant() TO service_role;
