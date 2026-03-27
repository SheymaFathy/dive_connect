-- تفعيل Realtime لجدولي الرسائل والمشاركين حتى تعمل الإشعارات المحلية من التطبيق.
-- نفّذ من SQL Editor في Supabase إن لم تستخدم migrations تلقائياً.
-- إذا ظهر خطأ "already member of publication" فالجدول مفعّل مسبقاً.

ALTER PUBLICATION supabase_realtime ADD TABLE public.messages;
ALTER PUBLICATION supabase_realtime ADD TABLE public.chat_participants;
