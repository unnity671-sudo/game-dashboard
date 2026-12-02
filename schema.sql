-- Run this once in your Supabase project's SQL Editor.
-- The dashboard exposes only authenticated, allowlisted members to its data.

create extension if not exists pgcrypto;

create table if not exists public.dashboard_members (
  email text primary key check (email = lower(email)),
  added_at timestamptz not null default now()
);

create table if not exists public.accounts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_at timestamptz not null default now()
);
create unique index if not exists accounts_name_unique_lower on public.accounts (lower(name));

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  account_id uuid not null references public.accounts(id) on delete cascade,
  name text not null,
  status text not null default 'Not set'
    check (status in ('Not set','In Progress','Testing','Review','Open Testing','Production','On Hold')),
  version text not null default '',
  created_at timestamptz not null default now()
);
create index if not exists games_account_id_idx on public.games (account_id);

alter table public.dashboard_members enable row level security;
alter table public.accounts enable row level security;
alter table public.games enable row level security;

revoke all on public.dashboard_members from anon, authenticated;
grant select on public.dashboard_members to authenticated;
revoke all on public.accounts, public.games from anon;
grant select, insert, update, delete on public.accounts, public.games to authenticated;

drop policy if exists member_reads_own_email on public.dashboard_members;
create policy member_reads_own_email on public.dashboard_members
  for select to authenticated
  using (email = lower((select auth.jwt() ->> 'email')));

drop policy if exists allowlisted_members_manage_accounts on public.accounts;
create policy allowlisted_members_manage_accounts on public.accounts
  for all to authenticated
  using (exists (
    select 1 from public.dashboard_members m
    where m.email = lower((select auth.jwt() ->> 'email'))
  ))
  with check (exists (
    select 1 from public.dashboard_members m
    where m.email = lower((select auth.jwt() ->> 'email'))
  ));

drop policy if exists allowlisted_members_manage_games on public.games;
create policy allowlisted_members_manage_games on public.games
  for all to authenticated
  using (exists (
    select 1 from public.dashboard_members m
    where m.email = lower((select auth.jwt() ->> 'email'))
  ))
  with check (exists (
    select 1 from public.dashboard_members m
    where m.email = lower((select auth.jwt() ->> 'email'))
  ));

insert into public.accounts (name)
select v.name
from (values ('NOVA'), ('EMPIREONE'), ('ORBIT'), ('PLAYZONE'), ('GAMEBLAZE'), ('GAMEHUNT')) as v(name)
where not exists (
  select 1 from public.accounts a where lower(a.name) = lower(v.name)
);

-- After inviting you and your partner in Supabase Auth, add both exact email
-- addresses to dashboard_members in the SQL Editor, in lowercase:
-- insert into public.dashboard_members (email) values
--   ('owner@example.com'), ('partner@example.com')
-- on conflict do nothing;
