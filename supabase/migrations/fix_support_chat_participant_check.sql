-- =============================================================================
-- Fix: "Sender is not a participant in this chat" (P0001) for Support Chats
-- =============================================================================
-- Support chats have participant_b = NULL. The existing trigger fails because
-- it doesn't handle NULL participant_b. This script replaces it.
--
-- HOW TO RUN:
-- 1. Open Supabase Dashboard → SQL Editor
-- 2. Paste this entire file
-- 3. Click "Run"
-- =============================================================================

-- Step 1: Find and drop the existing trigger (if it exists)
-- Common trigger names: check_message_sender, validate_message_participant, etc.
DO $$
DECLARE
  r RECORD;
BEGIN
  FOR r IN (
    SELECT tgname, tgrelid::regclass as table_name
    FROM pg_trigger
    WHERE tgrelid = 'public.messages'::regclass
      AND NOT tgisinternal
  ) LOOP
    EXECUTE format('DROP TRIGGER IF EXISTS %I ON public.messages', r.tgname);
    RAISE NOTICE 'Dropped trigger: % on %', r.tgname, r.table_name;
  END LOOP;
END $$;

-- Step 2: Create a new validation function that supports support chats
CREATE OR REPLACE FUNCTION public.check_message_sender_is_participant()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_participant_a uuid;
  v_participant_b uuid;
  v_admin_id uuid;
  v_tourist_id uuid;
  v_diver_id uuid;
  v_sender_id uuid;
BEGIN
  v_sender_id := NEW.sender_user_id;

  SELECT participant_a, participant_b, admin_id, tourist_id, diver_id
  INTO v_participant_a, v_participant_b, v_admin_id, v_tourist_id, v_diver_id
  FROM public.chats
  WHERE id = NEW.chat_id;

  -- Sender is allowed if they are:
  -- 1. participant_a (user in support chat or tourist in regular chat)
  -- 2. participant_b (diver in regular chat, or admin after claim)
  -- 3. admin_id (admin who claimed the support chat)
  -- 4. tourist_id (for support chats: tourist_id = user, diver_id = NULL)
  -- 5. diver_id (for support chats: diver_id = user, tourist_id = NULL)
  IF (v_participant_a = v_sender_id)
     OR (v_participant_b IS NOT NULL AND v_participant_b = v_sender_id)
     OR (v_admin_id IS NOT NULL AND v_admin_id = v_sender_id)
     OR (v_tourist_id IS NOT NULL AND v_tourist_id = v_sender_id)
     OR (v_diver_id IS NOT NULL AND v_diver_id = v_sender_id)
  THEN
    RETURN NEW;
  END IF;

  RAISE EXCEPTION 'Sender is not a participant in this chat'
    USING ERRCODE = 'P0001';
END;
$$;

-- Step 3: Create the trigger
DROP TRIGGER IF EXISTS check_message_sender_trigger ON public.messages;
CREATE TRIGGER check_message_sender_trigger
  BEFORE INSERT ON public.messages
  FOR EACH ROW
  EXECUTE FUNCTION public.check_message_sender_is_participant();

-- Step 4: Grant execute to authenticated users (if using RLS)
GRANT EXECUTE ON FUNCTION public.check_message_sender_is_participant() TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_message_sender_is_participant() TO service_role;
