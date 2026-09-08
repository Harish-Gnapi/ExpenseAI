create table if not exists public.ai_rate_windows (
  user_id uuid primary key references auth.users(id) on delete cascade,
  window_start timestamptz not null, requests integer not null
);
alter table public.ai_rate_windows enable row level security;
revoke all on public.ai_rate_windows from anon,authenticated;
create or replace function public.consume_ai_quota() returns boolean
language plpgsql security definer set search_path='' as $$
declare count_now integer;
begin
  if auth.uid() is null then return false; end if;
  insert into public.ai_rate_windows values(auth.uid(),date_trunc('minute',now()),1)
  on conflict(user_id) do update set
    window_start=date_trunc('minute',now()),
    requests=case when ai_rate_windows.window_start=date_trunc('minute',now())
      then ai_rate_windows.requests+1 else 1 end
  returning requests into count_now;
  return count_now <= 10;
end $$;
revoke all on function public.consume_ai_quota() from public,anon;
grant execute on function public.consume_ai_quota() to authenticated;
