-- ============================================================
--  Expense Tracker — Supabase SQL Schema  (V1 + V2)
--  Run this in your Supabase SQL Editor (Dashboard → SQL Editor)
--  Safe to re-run: uses IF NOT EXISTS / ADD COLUMN IF NOT EXISTS
-- ============================================================

-- ── Enable UUID extension ──────────────────────────────────────────────────
create extension if not exists "pgcrypto";

-- ============================================================
--  1. profiles
-- ============================================================
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  email       text,
  full_name   text,
  created_at  timestamptz default now() not null
);

alter table public.profiles enable row level security;

create policy "Users can view own profile"
  on public.profiles for select
  using (auth.uid() = id);

create policy "Users can insert own profile"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "Users can update own profile"
  on public.profiles for update
  using (auth.uid() = id);

-- ============================================================
--  2. transactions
-- ============================================================
create table if not exists public.transactions (
  id                  uuid primary key default gen_random_uuid(),
  user_id             uuid not null references auth.users(id) on delete cascade,
  title               text not null,
  amount              numeric(12,2) not null check (amount > 0),
  category            text not null,
  date                date not null,
  notes               text,
  merchant            text,                        -- V2: extracted merchant name
  custom_category_id  uuid,
  source              text not null default 'manual'
                      check (source in ('manual', 'notification', 'receipt')),
  review_status       text not null default 'confirmed'
                      check (review_status in ('confirmed', 'needsReview')),
  created_at          timestamptz default now() not null
);

-- V2: add merchant column if table already exists from V1
do $$ begin
  alter table public.transactions add column if not exists merchant text;
exception when others then null;
end $$;

create index if not exists transactions_user_id_idx  on public.transactions(user_id);
create index if not exists transactions_date_idx      on public.transactions(date desc);
create index if not exists transactions_merchant_idx  on public.transactions(user_id, merchant);
create index if not exists transactions_review_queue_idx on public.transactions(user_id, review_status, date desc);

alter table public.transactions enable row level security;

create policy "Users can select own transactions"
  on public.transactions for select
  using (auth.uid() = user_id);

create policy "Users can insert own transactions"
  on public.transactions for insert
  with check (auth.uid() = user_id);

create policy "Users can update own transactions"
  on public.transactions for update
  using (auth.uid() = user_id);

create policy "Users can delete own transactions"
  on public.transactions for delete
  using (auth.uid() = user_id);

-- ============================================================
--  3. custom_categories
-- ============================================================
create table if not exists public.custom_categories (
  id                uuid primary key default gen_random_uuid(),
  user_id           uuid not null references auth.users(id) on delete cascade,
  name              text not null,
  icon_code_point   int  not null,
  icon_font_family  text not null default 'MaterialIcons',
  color_value       bigint not null,
  created_at        timestamptz default now() not null
);

create index if not exists custom_categories_user_id_idx on public.custom_categories(user_id);

alter table public.custom_categories enable row level security;

create policy "Users can select own custom categories"
  on public.custom_categories for select
  using (auth.uid() = user_id);

create policy "Users can insert own custom categories"
  on public.custom_categories for insert
  with check (auth.uid() = user_id);

create policy "Users can delete own custom categories"
  on public.custom_categories for delete
  using (auth.uid() = user_id);

-- ============================================================
--  4. budgets
-- ============================================================
create table if not exists public.budgets (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  category    text not null,
  amount      numeric(12,2) not null check (amount > 0),
  month       smallint not null check (month between 1 and 12),
  year        int not null,
  created_at  timestamptz default now() not null,
  constraint budgets_unique unique (user_id, category, month, year)
);

create index if not exists budgets_user_month_idx
  on public.budgets(user_id, month, year);

alter table public.budgets enable row level security;

create policy "Users can select own budgets"
  on public.budgets for select
  using (auth.uid() = user_id);

create policy "Users can insert own budgets"
  on public.budgets for insert
  with check (auth.uid() = user_id);

create policy "Users can update own budgets"
  on public.budgets for update
  using (auth.uid() = user_id);

create policy "Users can delete own budgets"
  on public.budgets for delete
  using (auth.uid() = user_id);

-- ============================================================
--  5. merchant_rules  (V2)
--     Maps merchant keywords → expense categories.
--     Seeded with common Indian merchants; users can add custom rules.
-- ============================================================
create table if not exists public.merchant_rules (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid references auth.users(id) on delete cascade,  -- null = global rule
  keyword     text not null,         -- lowercase keyword to match
  category    text not null,         -- matches ExpenseCategory.name
  priority    int  not null default 0,
  created_at  timestamptz default now() not null
);

create index if not exists merchant_rules_keyword_idx on public.merchant_rules(keyword);

alter table public.merchant_rules enable row level security;

-- Global rules (user_id IS NULL) are readable by everyone
create policy "Anyone can read global merchant rules"
  on public.merchant_rules for select
  using (user_id is null or auth.uid() = user_id);

create policy "Users can insert own merchant rules"
  on public.merchant_rules for insert
  with check (auth.uid() = user_id);

create policy "Users can delete own merchant rules"
  on public.merchant_rules for delete
  using (auth.uid() = user_id);

-- Seed global rules (only inserted if they don't already exist)
insert into public.merchant_rules (keyword, category, priority)
select keyword, category, 10 from (values
  ('swiggy',     'food'),
  ('zomato',     'food'),
  ('uber eats',  'food'),
  ('dominos',    'food'),
  ('mcdonalds',  'food'),
  ('kfc',        'food'),
  ('starbucks',  'food'),
  ('blinkit',    'food'),
  ('zepto',      'food'),
  ('bigbasket',  'food'),
  ('uber',       'transport'),
  ('ola',        'transport'),
  ('rapido',     'transport'),
  ('irctc',      'transport'),
  ('redbus',     'transport'),
  ('indigo',     'transport'),
  ('spicejet',   'transport'),
  ('netflix',    'entertainment'),
  ('spotify',    'entertainment'),
  ('hotstar',    'entertainment'),
  ('prime video','entertainment'),
  ('bookmyshow', 'entertainment'),
  ('pvr',        'entertainment'),
  ('amazon',     'shopping'),
  ('flipkart',   'shopping'),
  ('myntra',     'shopping'),
  ('meesho',     'shopping'),
  ('nykaa',      'shopping'),
  ('ajio',       'shopping'),
  ('airtel',     'bills'),
  ('jio',        'bills'),
  ('bsnl',       'bills'),
  ('tatapower',  'bills'),
  ('bescom',     'bills'),
  ('apollo',     'health'),
  ('medplus',    'health'),
  ('1mg',        'health'),
  ('cult fit',   'health'),
  ('udemy',      'education'),
  ('coursera',   'education'),
  ('unacademy',  'education')
) as t(keyword, category)
where not exists (
  select 1 from public.merchant_rules where merchant_rules.keyword = t.keyword and user_id is null
);

-- ============================================================
--  6. subscriptions  (V2)
--     Stores detected recurring payment records.
--     Populated by app-side detection; updated monthly.
-- ============================================================
create table if not exists public.subscriptions (
  id           uuid primary key default gen_random_uuid(),
  user_id      uuid not null references auth.users(id) on delete cascade,
  merchant     text not null,
  amount       numeric(12,2) not null,
  category     text not null,
  month_count  int not null default 2,   -- number of months detected
  active       boolean not null default true,
  last_seen    date,
  created_at   timestamptz default now() not null,
  constraint subscriptions_unique unique (user_id, merchant, amount)
);

create index if not exists subscriptions_user_id_idx on public.subscriptions(user_id);

alter table public.subscriptions enable row level security;

create policy "Users can select own subscriptions"
  on public.subscriptions for select
  using (auth.uid() = user_id);

create policy "Users can upsert own subscriptions"
  on public.subscriptions for insert
  with check (auth.uid() = user_id);

create policy "Users can update own subscriptions"
  on public.subscriptions for update
  using (auth.uid() = user_id);

create policy "Users can delete own subscriptions"
  on public.subscriptions for delete
  using (auth.uid() = user_id);

-- ============================================================
--  Done!  6 tables:
--    profiles, transactions, custom_categories,
--    budgets, merchant_rules, subscriptions
-- ============================================================
