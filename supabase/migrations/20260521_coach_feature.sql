-- ============================================================
--  Finance Coach Feature SQL Migration
-- ============================================================

-- Enable pgcrypto if not exists (for gen_random_uuid)
create extension if not exists "pgcrypto";

-- ============================================================
--  1. coach_profile
-- ============================================================
create table if not exists public.coach_profile (
  id                    uuid primary key default gen_random_uuid(),
  user_id               uuid not null references auth.users(id) on delete cascade unique,
  monthly_income        numeric(12,2),
  food_estimate         numeric(12,2),
  transport_estimate    numeric(12,2),
  entertainment_estimate numeric(12,2),
  upgraded_to_actual    boolean default false not null,
  created_at            timestamptz default now() not null
);

create index if not exists coach_profile_user_id_idx on public.coach_profile(user_id);

alter table public.coach_profile enable row level security;

create policy "Users can select own coach profile"
  on public.coach_profile for select
  using (auth.uid() = user_id);

create policy "Users can insert own coach profile"
  on public.coach_profile for insert
  with check (auth.uid() = user_id);

create policy "Users can update own coach profile"
  on public.coach_profile for update
  using (auth.uid() = user_id);

create policy "Users can delete own coach profile"
  on public.coach_profile for delete
  using (auth.uid() = user_id);

-- ============================================================
--  2. coach_goals
-- ============================================================
create table if not exists public.coach_goals (
  id                      uuid primary key default gen_random_uuid(),
  user_id                 uuid not null references auth.users(id) on delete cascade,
  goal_name               text not null,
  target_amount           numeric(12,2) not null check (target_amount > 0),
  deadline                date not null,
  monthly_savings_target  numeric(12,2),
  current_streak          int default 0 not null,
  last_streak_checked_at  timestamptz,
  data_source             text check (data_source in ('actual', 'self_reported', 'partial')),
  created_at              timestamptz default now() not null
);

create index if not exists coach_goals_user_id_idx on public.coach_goals(user_id);

alter table public.coach_goals enable row level security;

create policy "Users can select own coach goals"
  on public.coach_goals for select
  using (auth.uid() = user_id);

create policy "Users can insert own coach goals"
  on public.coach_goals for insert
  with check (auth.uid() = user_id);

create policy "Users can update own coach goals"
  on public.coach_goals for update
  using (auth.uid() = user_id);

create policy "Users can delete own coach goals"
  on public.coach_goals for delete
  using (auth.uid() = user_id);
