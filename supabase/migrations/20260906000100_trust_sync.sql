-- Deploy before the Stage 1 client. Older clients may read but must upgrade to write.
begin;
alter table public.transactions add column if not exists revision bigint not null default 0;
alter table public.transactions add column if not exists updated_at timestamptz not null default now();
alter table public.transactions add column if not exists deleted_at timestamptz;

create table if not exists public.transaction_heads (
  entity_id uuid primary key, user_id uuid not null references auth.users(id) on delete cascade,
  revision bigint not null, deleted boolean not null default false
);
insert into public.transaction_heads(entity_id,user_id,revision,deleted)
select id,user_id,revision,deleted_at is not null from public.transactions
on conflict do nothing;
create table if not exists public.transaction_receipts (
  operation_id uuid primary key, user_id uuid not null references auth.users(id) on delete cascade,
  entity_id uuid not null, request jsonb not null, revision bigint not null,
  created_at timestamptz not null default now()
);
alter table public.transaction_heads enable row level security;
alter table public.transaction_receipts enable row level security;
revoke all on public.transaction_heads, public.transaction_receipts from anon, authenticated;

create or replace function public.apply_expense_operation(
  operation_id uuid, entity_id uuid, expected_revision bigint, operation_kind text, payload jsonb
) returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  owner_id uuid := auth.uid();
  head public.transaction_heads%rowtype;
  receipt public.transaction_receipts%rowtype;
  request_body jsonb := jsonb_build_object('entity',entity_id,'expected',expected_revision,'kind',operation_kind,'payload',payload);
  next_revision bigint;
begin
  if owner_id is null then raise exception 'authentication_required' using errcode='28000'; end if;
  if expected_revision is null or expected_revision < 0 or operation_kind is null or operation_kind not in ('upsert','delete') then
    raise exception 'invalid_operation' using errcode='22023';
  end if;
  -- Serialize by entity across accounts, including inserts into an absent row.
  perform pg_advisory_xact_lock(hashtextextended(entity_id::text,0));
  select * into receipt from public.transaction_receipts r where r.operation_id=apply_expense_operation.operation_id;
  if found then
    if receipt.user_id <> owner_id or receipt.request <> request_body then
      raise exception 'operation_mismatch' using errcode='22023';
    end if;
    return jsonb_build_object('revision',receipt.revision);
  end if;
  select * into head from public.transaction_heads h where h.entity_id=apply_expense_operation.entity_id;
  if found and head.user_id <> owner_id then raise exception 'ownership_denied' using errcode='42501'; end if;
  if coalesce(head.revision,0) <> expected_revision then
    raise exception 'revision_conflict' using errcode='P0001';
  end if;
  next_revision := expected_revision+1;
  if operation_kind='upsert' then
    if payload is null or jsonb_typeof(payload)<>'object' or
       (payload->>'amount')::numeric <= 0 or (payload->>'amount')::numeric <> round((payload->>'amount')::numeric,2) then
      raise exception 'invalid_expense' using errcode='22023';
    end if;
    insert into public.transactions(id,user_id,title,amount,category,date,notes,merchant,
      custom_category_id,source,review_status,revision,updated_at,deleted_at)
    values(entity_id,owner_id,payload->>'title',(payload->>'amount')::numeric,payload->>'category',
      (payload->>'date')::date,payload->>'notes',payload->>'merchant',
      (payload->>'custom_category_id')::uuid,payload->>'source',payload->>'review_status',next_revision,now(),null)
    on conflict(id) do update set title=excluded.title,amount=excluded.amount,category=excluded.category,
      date=excluded.date,notes=excluded.notes,merchant=excluded.merchant,custom_category_id=excluded.custom_category_id,
      source=excluded.source,review_status=excluded.review_status,revision=excluded.revision,updated_at=now(),deleted_at=null
      where transactions.user_id=owner_id;
    if not found then raise exception 'ownership_denied' using errcode='42501'; end if;
  else
    update public.transactions t set deleted_at=now(),updated_at=now(),revision=next_revision
      where t.id=entity_id and t.user_id=owner_id;
  end if;
  insert into public.transaction_heads values(entity_id,owner_id,next_revision,operation_kind='delete')
    on conflict on constraint transaction_heads_pkey do update set revision=excluded.revision,deleted=excluded.deleted;
  insert into public.transaction_receipts values(operation_id,owner_id,entity_id,request_body,next_revision,now());
  return jsonb_build_object('revision',next_revision);
end $$;
revoke all on function public.apply_expense_operation(uuid,uuid,bigint,text,jsonb) from public, anon;
grant execute on function public.apply_expense_operation(uuid,uuid,bigint,text,jsonb) to authenticated;
-- Force all ledger mutations through revision/idempotency checks.
revoke insert, update, delete on public.transactions from authenticated, anon;
commit;
