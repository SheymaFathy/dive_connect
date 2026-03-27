-- =============================================================================
-- استعلام تشخيصي: عرض بنية جدول messages
-- =============================================================================
-- شغّل هذا أولاً في SQL Editor لمعرفة الأعمدة الحالية
-- =============================================================================

SELECT
  column_name,
  data_type,
  is_nullable,
  column_default
FROM information_schema.columns
WHERE table_schema = 'public'
  AND table_name = 'messages'
ORDER BY ordinal_position;
