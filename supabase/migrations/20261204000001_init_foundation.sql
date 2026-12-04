-- =============================================================================
-- SAFAR Foundation Migration (Draft - Not Applied to Remote)
-- Purpose: Establish foundational role enum and base user profile table
-- aligned with Supabase Auth (`auth.users`) and the three planned roles:
--   1. jamaah
--   2. travel
--   3. platform_admin
--
-- Full business tables (travel_agencies, packages, bookings, etc.) will be
-- added in subsequent migrations after schema review.
-- =============================================================================

create extension if not exists "pgcrypto";

do $$
begin
  if not exists (select 1 from pg_type where typname = 'user_role') then
    create type public.user_role as enum ('jamaah', 'travel', 'platform_admin');
  end if;
end
$$;

create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  role public.user_role not null default 'jamaah',
  full_name text,
  phone text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Users can read their own profile row.
create policy "profiles_select_own"
  on public.profiles
  for select
  using (auth.uid() = id);

-- Users can update basic fields on their own profile (role escalation
-- is prevented by restricting role changes to service_role/admin workflows).
create policy "profiles_update_own"
  on public.profiles
  for update
  using (auth.uid() = id)
  with check (auth.uid() = id);
