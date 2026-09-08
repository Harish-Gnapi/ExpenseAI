-- Persist transaction provenance and the automatic-capture review workflow.
alter table public.transactions
  add column if not exists source text not null default 'manual'
    check (source in ('manual', 'notification', 'receipt')),
  add column if not exists review_status text not null default 'confirmed'
    check (review_status in ('confirmed', 'needsReview'));

update public.transactions
set source = 'notification'
where notes = 'Auto-detected from notification'
  and source = 'manual';

update public.transactions
set review_status = 'needsReview'
where source = 'notification'
  and (lower(coalesce(merchant, 'unknown')) = 'unknown' or category = 'other');

create index if not exists transactions_review_queue_idx
  on public.transactions(user_id, review_status, date desc);
