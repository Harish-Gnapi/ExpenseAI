-- ============================================================
--  Add frequency column to financial_goals table safely
-- ============================================================

alter table public.financial_goals 
add column if not exists frequency text default 'monthly' 
check (frequency in ('weekly', 'monthly'));
