-- =============================================================================
-- SAFAR Auth & Profiles Security Migration (Draft - Not Applied to Remote)
-- Purpose:
--   1. Automatically provision a `public.profiles` row on `auth.users` insert
--      with default role `jamaah` and duplicate protection.
--   2. Prevent client-side privilege escalation on `public.profiles.role`
--      using both column-level privileges and a BEFORE UPDATE trigger.
--   3. Provide a controlled server/admin mechanism for `travel` and
--      `platform_admin` role assignment.
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. Automatic Profile Provisioning (`auth.users` -> `public.profiles`)
-- -----------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_full_name text;
  v_avatar_url text;
begin
  v_full_name := coalesce(
    new.raw_user_meta_data ->> 'full_name',
    new.raw_user_meta_data ->> 'name'
  );
  v_avatar_url := coalesce(
    new.raw_user_meta_data ->> 'avatar_url',
    new.raw_user_meta_data ->> 'picture'
  );

  insert into public.profiles (id, role, full_name, avatar_url)
  values (
    new.id,
    'jamaah'::public.user_role,
    v_full_name,
    v_avatar_url
  )
  on conflict (id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute function public.handle_new_user();

-- -----------------------------------------------------------------------------
-- 2. Anti-Privilege-Escalation on `public.profiles`
-- -----------------------------------------------------------------------------
-- Column-level restriction: authenticated clients may only update basic
-- profile attributes, never `id`, `role`, or `created_at`.
revoke update on public.profiles from anon, authenticated;
grant update (full_name, phone, avatar_url) on public.profiles to authenticated;

-- Defense-in-depth trigger: blocks any `role` mutation unless executed by
-- `service_role` (Edge Functions / server-side provisioning) or a privileged
-- database role (e.g. `postgres` / `supabase_admin`).
create or replace function public.prevent_profile_role_escalation()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at := now();

  if new.role is distinct from old.role then
    if coalesce(auth.role(), '') <> 'service_role'
       and current_user not in ('postgres', 'supabase_admin', 'service_role') then
      raise exception 'Insufficient privileges to modify user role'
        using errcode = '42501';
    end if;
  end if;

  return new;
end;
$$;

drop trigger if exists trg_profiles_prevent_role_escalation on public.profiles;
create trigger trg_profiles_prevent_role_escalation
  before update on public.profiles
  for each row
  execute function public.prevent_profile_role_escalation();

-- -----------------------------------------------------------------------------
-- 3. Controlled Role Assignment for `travel` & `platform_admin`
-- -----------------------------------------------------------------------------
-- - `platform_admin` can ONLY be assigned via `service_role` or direct SQL
--   provisioning by platform operators (never via client RPC).
-- - `travel` role can be granted by an existing `platform_admin` through this
--   SECURITY DEFINER function (or via a `service_role` Edge Function) after
--   legal verification.
create or replace function public.admin_grant_travel_role(target_user_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_caller_role public.user_role;
begin
  select p.role
    into v_caller_role
    from public.profiles p
   where p.id = auth.uid();

  if v_caller_role is distinct from 'platform_admin'::public.user_role then
    raise exception 'Only platform_admin may grant travel role'
      using errcode = '42501';
  end if;

  update public.profiles
     set role = 'travel'::public.user_role,
         updated_at = now()
   where id = target_user_id
     and role = 'jamaah'::public.user_role;

  if not found then
    raise exception 'Target profile not found or not eligible for travel role'
      using errcode = 'P0002';
  end if;
end;
$$;

revoke all on function public.admin_grant_travel_role(uuid) from public;
grant execute on function public.admin_grant_travel_role(uuid) to authenticated;
