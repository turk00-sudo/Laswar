-- LAST WAR HIDEOUT: shared database foundation
-- Run this file in Supabase SQL Editor after creating a Supabase project.
-- Never put a service_role key in the website.

create table if not exists public.records (
  id uuid primary key default gen_random_uuid(),
  server integer not null check (server between 2290 and 2308),
  record_type text not null check (record_type in ('mission', 'truck', 'player')),
  data jsonb not null default '{}'::jsonb,
  owner_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists records_server_type_idx
  on public.records (server, record_type, created_at desc);

alter table public.records enable row level security;

-- Signed-in members can see shared community records.
drop policy if exists "Members can read shared records" on public.records;
create policy "Members can read shared records"
  on public.records for select
  to authenticated
  using (true);

-- Members can add records only under their own account.
drop policy if exists "Members can add own records" on public.records;
create policy "Members can add own records"
  on public.records for insert
  to authenticated
  with check (auth.uid() = owner_id);

-- Members can edit and delete only records they created.
drop policy if exists "Members can update own records" on public.records;
create policy "Members can update own records"
  on public.records for update
  to authenticated
  using (auth.uid() = owner_id)
  with check (auth.uid() = owner_id);

drop policy if exists "Members can delete own records" on public.records;
create policy "Members can delete own records"
  on public.records for delete
  to authenticated
  using (auth.uid() = owner_id);

-- Optional helper index for member-owned records.
create index if not exists records_owner_idx on public.records (owner_id);
