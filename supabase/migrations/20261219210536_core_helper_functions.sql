-- Helper functions and integrity triggers for the core tables (Task 3).
-- Trigger helpers live in the non-exposed "private" schema. The two RLS
-- helpers stay in public because policies call them by name.

create schema if not exists private;

-- Nobody outside the database owner needs to reach the private schema.
revoke all on schema private from public;

-- ---------------------------------------------------------------------------
-- updated_at trigger
-- ---------------------------------------------------------------------------

create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger users_set_updated_at
  before update on public.users
  for each row execute function private.set_updated_at();

create trigger family_spaces_set_updated_at
  before update on public.family_spaces
  for each row execute function private.set_updated_at();

create trigger family_memberships_set_updated_at
  before update on public.family_memberships
  for each row execute function private.set_updated_at();

create trigger care_recipients_set_updated_at
  before update on public.care_recipients
  for each row execute function private.set_updated_at();

create trigger care_recipient_relationships_set_updated_at
  before update on public.care_recipient_relationships
  for each row execute function private.set_updated_at();

-- ---------------------------------------------------------------------------
-- Last active admin rule (docs/DATABASE.md section 3)
-- ---------------------------------------------------------------------------

-- A family space must always keep at least one active admin. The space row is
-- locked while the check runs so two admins demoting each other at the same
-- time cannot both pass the check.
create or replace function private.enforce_last_active_admin()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_space_id uuid := old.family_space_id;
begin
  if old.role <> 'admin' or old.status <> 'active' then
    return null;
  end if;

  -- The row stays an active admin of the same space: nothing was lost.
  if tg_op = 'UPDATE'
    and new.family_space_id = old.family_space_id
    and new.role = 'admin'
    and new.status = 'active' then
    return null;
  end if;

  perform 1
  from public.family_spaces s
  where s.id = v_space_id
  for update;

  if not exists (
    select 1
    from public.family_memberships m
    where m.family_space_id = v_space_id
      and m.id <> old.id
      and m.role = 'admin'
      and m.status = 'active'
  ) then
    raise exception 'family space % must keep at least one active admin', v_space_id
      using errcode = '23514';
  end if;

  return null;
end;
$$;

create trigger family_memberships_enforce_last_active_admin
  after update or delete on public.family_memberships
  for each row execute function private.enforce_last_active_admin();

-- ---------------------------------------------------------------------------
-- RLS helpers (docs/DATABASE.md section 9)
-- ---------------------------------------------------------------------------

-- True when the signed-in Clerk user has an active membership in the space.
create or replace function public.is_space_member(space uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.family_memberships m
    where m.family_space_id = space
      and m.user_id = (select auth.jwt() ->> 'sub')
      and m.status = 'active'
  );
$$;

-- Role of the signed-in Clerk user in the space, or null when not a member.
create or replace function public.space_role(space uuid)
returns public.member_role
language sql
stable
security definer
set search_path = ''
as $$
  select m.role
  from public.family_memberships m
  where m.family_space_id = space
    and m.user_id = (select auth.jwt() ->> 'sub')
    and m.status = 'active';
$$;

comment on function public.is_space_member(uuid) is
  'True when the signed-in Clerk user is an active member of the family space.';
comment on function public.space_role(uuid) is
  'Role of the signed-in Clerk user in the family space, or null when not an active member.';

-- Supabase's default privileges grant EXECUTE on new functions to anon and
-- authenticated, so revoke them explicitly before granting back what is needed.
revoke execute on function public.is_space_member(uuid) from public, anon, authenticated;
revoke execute on function public.space_role(uuid) from public, anon, authenticated;
grant execute on function public.is_space_member(uuid) to authenticated, service_role;
grant execute on function public.space_role(uuid) to authenticated, service_role;
