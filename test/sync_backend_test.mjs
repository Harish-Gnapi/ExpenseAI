// Run with Node after installing @electric-sql/pglite into .local-tools/sql-test.
import { PGlite } from '../.local-tools/sql-test/node_modules/@electric-sql/pglite/dist/index.js';
import { readFile } from 'node:fs/promises';
import assert from 'node:assert/strict';
const db=new PGlite();
await db.exec(`create role anon; create role authenticated; create schema auth;
create table auth.users(id uuid primary key);
create function auth.uid() returns uuid language sql stable as
 $$ select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid $$;
create table public.transactions(id uuid primary key,user_id uuid not null references auth.users(id),
title text not null,amount numeric(12,2) not null check(amount>0),category text not null,date date not null,
notes text,merchant text,custom_category_id uuid,source text not null,review_status text not null,
created_at timestamptz default now());
alter table public.transactions enable row level security;
create policy own_read on public.transactions for select using(auth.uid()=user_id);
grant usage on schema public,auth to authenticated;
grant select,insert,update,delete on public.transactions to authenticated;
insert into auth.users values('00000000-0000-0000-0000-000000000001'),('00000000-0000-0000-0000-000000000002');`);
for (const name of ['20260906000100_trust_sync.sql','20260906000200_ai_quota.sql']) {
  await db.exec(await readFile(new URL('../supabase/migrations/'+name,import.meta.url),'utf8'));
}
await db.exec(`set role authenticated; set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';`);
const id='10000000-0000-0000-0000-000000000001';
const op='20000000-0000-0000-0000-000000000001';
const payload={title:'Lunch',amount:250,category:'food',date:'2026-09-05',source:'manual',review_status:'confirmed'};
const apply=(operation,revision,kind,data=payload)=>db.query(
 'select public.apply_expense_operation($1::uuid,$2::uuid,$3::bigint,$4::text,$5::jsonb) as result',
 [operation,id,revision,kind,JSON.stringify(data)]);
assert.equal((await apply(op,0,'upsert')).rows[0].result.revision,1);
assert.equal((await apply(op,0,'upsert')).rows[0].result.revision,1);
assert.equal((await db.query('select count(*)::int as n from transactions')).rows[0].n,1);
await assert.rejects(apply(op,0,'upsert',{...payload,amount:300}));
await assert.rejects(apply('20000000-0000-0000-0000-000000000002',0,'upsert'));
await db.exec(`set request.jwt.claim.sub='00000000-0000-0000-0000-000000000002'`);
assert.equal((await db.query('select count(*)::int as n from transactions')).rows[0].n,0);
await assert.rejects(apply('20000000-0000-0000-0000-000000000003',1,'delete',{}));
await db.exec(`set request.jwt.claim.sub='00000000-0000-0000-0000-000000000001'`);
assert.equal((await apply('20000000-0000-0000-0000-000000000004',1,'delete',{})).rows[0].result.revision,2);
assert.equal((await db.query('select count(*)::int as n from transactions where deleted_at is null')).rows[0].n,0);
await assert.rejects(db.exec(`delete from transactions`));
for(let i=0;i<10;i++) assert.equal((await db.query('select consume_ai_quota() as ok')).rows[0].ok,true);
assert.equal((await db.query('select consume_ai_quota() as ok')).rows[0].ok,false);
await db.close();
console.log('Backend checks passed: replay, payload mismatch, conflicts, RLS, ownership, tombstones, direct-write rejection and quota.');
