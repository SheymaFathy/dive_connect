-- =============================================================================
-- Fix: رسائل الديفر لا تصل - دعم chat_participants في الـ trigger
-- =============================================================================
-- الشاتات التي تستخدم chat_participants فقط (بدون tourist_id/diver_id في chats)
-- تفشل عند الإرسال. هذا السكربت يضيف فحص chat_participants كبديل.
--
-- HOW TO RUN:
-- 1. Open Supabase Dashboard → SQL Editor
-- 2. Paste this entire file
-- 3. Click "Run"
-- =============================================================================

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
  v_in_chat_participants boolean;
BEGIN
  v_sender_id := COALESCE(NEW.sender_user_id, NEW.sender_id);

  -- 1. فحص جدول chats (tourist_id, diver_id, participant_a, participant_b, admin_id)
  SELECT participant_a, participant_b, admin_id, tourist_id, diver_id
  INTO v_participant_a, v_participant_b, v_admin_id, v_tourist_id, v_diver_id
  FROM public.chats
  WHERE id = NEW.chat_id;

  IF (v_participant_a = v_sender_id)
     OR (v_participant_b IS NOT NULL AND v_participant_b = v_sender_id)
     OR (v_admin_id IS NOT NULL AND v_admin_id = v_sender_id)
     OR (v_tourist_id IS NOT NULL AND v_tourist_id = v_sender_id)
     OR (v_diver_id IS NOT NULL AND v_diver_id = v_sender_id)
  THEN
    RETURN NEW;
  END IF;

  -- 2. فحص chat_participants (للشاتات التي تعتمد على participants فقط)
  SELECT EXISTS (
    SELECT 1 FROM public.chat_participants
    WHERE chat_id = NEW.chat_id AND user_id = v_sender_id
  ) INTO v_in_chat_participants;

  IF v_in_chat_participants THEN
    RETURN NEW;
  END IF;

  RAISE EXCEPTION 'Sender is not a participant in this chat'
    USING ERRCODE = 'P0001';
END;
$$;
