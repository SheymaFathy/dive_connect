-- =============================================================================
-- إصلاح جدول messages للترتيب الزمني الصحيح
-- =============================================================================
-- يشغّل هذا السكربت:
-- 1. إضافة created_at إذا لم يكن موجوداً
-- 2. تحديث القيم الفارغة
-- 3. إنشاء index للترتيب السريع
--
-- HOW TO RUN: Supabase Dashboard → SQL Editor → Paste → Run
-- =============================================================================

-- 1. إضافة عمود created_at إذا لم يكن موجوداً
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'messages'
      AND column_name = 'created_at'
  ) THEN
    ALTER TABLE public.messages
    ADD COLUMN created_at timestamptz DEFAULT now() NOT NULL;
    RAISE NOTICE 'Added created_at column to messages';
  ELSE
    RAISE NOTICE 'created_at already exists';
  END IF;
END $$;

-- 2. تحديث أي صفوف قديمة بدون created_at (إن وُجدت)
UPDATE public.messages
SET created_at = now()
WHERE created_at IS NULL;

-- 3. جعل العمود NOT NULL (إن لم يكن)
ALTER TABLE public.messages
  ALTER COLUMN created_at SET NOT NULL;

-- 4. التأكد من قيمة افتراضية للصفوف الجديدة
ALTER TABLE public.messages
  ALTER COLUMN created_at SET DEFAULT now();

-- 5. Index للترتيب السريع عند جلب الرسائل حسب chat_id + created_at
DROP INDEX IF EXISTS idx_messages_chat_created;
CREATE INDEX idx_messages_chat_created
  ON public.messages (chat_id, created_at ASC);

-- 6. عرض بنية الجدول الحالية (للتحقق)
-- SELECT column_name, data_type, is_nullable, column_default
-- FROM information_schema.columns
-- WHERE table_schema = 'public' AND table_name = 'messages'
-- ORDER BY ordinal_position;
