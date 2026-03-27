-- =============================================================================
-- user_presence: تتبع آخر ظهور للمستخدمين (للـ Active Now)
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.user_presence (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  last_seen timestamptz NOT NULL DEFAULT now()
);

-- RLS
ALTER TABLE public.user_presence ENABLE ROW LEVEL SECURITY;

-- أي مستخدم مصادق يمكنه قراءة الحضور (لمعرفة من متصل)
CREATE POLICY "Anyone can read user presence"
  ON public.user_presence FOR SELECT
  TO authenticated
  USING (true);

-- المستخدم يمكنه فقط تحديث/إدراج سجله الخاص
CREATE POLICY "Users can upsert own presence"
  ON public.user_presence FOR ALL
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
