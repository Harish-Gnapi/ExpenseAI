-- ============================================================
--  Create coach_manual_savings table safely
-- ============================================================

create table if not exists public.coach_manual_savings (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  goal_id     uuid not null references public.coach_goals(id) on delete cascade,
  amount      numeric(12,2) not null,
  note        text,
  date        date not null,
  created_at  timestamptz default now() not null
);

create index if not exists coach_manual_savings_goal_idx on public.coach_manual_savings(goal_id);

alter table public.coach_manual_savings enable row level security;

-- Row Level Security Policies
create policy "Users can select own coach manual savings"
  on public.coach_manual_savings for select
  using (auth.uid() = user_id);

create policy "Users can insert own coach manual savings"
  on public.coach_manual_savings for insert
  with check (auth.uid() = user_id);

create policy "Users can delete own coach manual savings"
  on public.coach_manual_savings for delete
  using (auth.uid() = user_id);
