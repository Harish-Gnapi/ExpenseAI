-- ============================================================
-- Add salary_day column to coach_profile table
-- ============================================================

ALTER TABLE public.coach_profile 
ADD COLUMN IF NOT EXISTS salary_day integer DEFAULT 31 NOT NULL 
CHECK (salary_day >= 1 AND salary_day <= 31);
