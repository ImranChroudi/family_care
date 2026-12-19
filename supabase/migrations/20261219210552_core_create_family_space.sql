-- create_family_space: onboarding RPC (docs/DATABASE.md sections 9 and 10, D1).
--
-- Creates, in one transaction:
--   1. the caller's public.users profile when it does not exist yet,
--   2. the family space,
--   3. the caller's active admin membership,
--   4. the care recipient,
--   5. the caller's relationship label for that recipient.
--
-- The user id always comes from the Clerk token (auth.jwt()->>'sub'), never
-- from a parameter. When the profile must be created, the Clerk session token
-- must also carry the custom claims "email" and "full_name" (see
-- supabase/README.md). Existing profiles are never overwritten.
--
-- v1 creates exactly one care recipient here; the schema still allows more.

create or replace function public.create_family_space(
  space_name text,
  recipient_name text,
  relationship_label text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user_id text := (select auth.jwt() ->> 'sub');
  v_space_name text := btrim(space_name);
  v_recipient_name text := btrim(recipient_name);
  v_relationship_label text := btrim(relationship_label);
  v_full_name text;
  v_email text;
  v_space_id uuid;
  v_membership_id uuid;
  v_recipient_id uuid;
begin
  if v_user_id is null or v_user_id = '' then
    raise exception 'create_family_space requires a signed-in Clerk user'
      using errcode = '28000';
  end if;

  if v_space_name is null or v_space_name = '' then
    raise exception 'space_name must not be blank'
      using errcode = '22023';
  end if;

  if v_recipient_name is null or v_recipient_name = '' then
    raise exception 'recipient_name must not be blank'
      using errcode = '22023';
  end if;

  if v_relationship_label is null or v_relationship_label = '' then
    raise exception 'relationship_label must not be blank'
      using errcode = '22023';
  end if;

  if length(v_space_name) > 200
    or length(v_recipient_name) > 200
    or length(v_relationship_label) > 200 then
    raise exception 'space_name, recipient_name and relationship_label must be 200 characters or fewer'
      using errcode = '22023';
  end if;

  if not exists (
    select 1 from public.users u where u.id = v_user_id
  ) then
    v_full_name := (select auth.jwt() ->> 'full_name');
    v_email := (select auth.jwt() ->> 'email');

    if v_full_name is null or btrim(v_full_name) = ''
      or v_email is null or btrim(v_email) = '' then
      raise exception 'create_family_space needs the email and full_name claims in the Clerk session token'
        using errcode = '22023';
    end if;

    insert into public.users (id, full_name, email)
    values (v_user_id, btrim(v_full_name), lower(btrim(v_email)))
    on conflict (id) do nothing;
  end if;

  insert into public.family_spaces (name, created_by_user_id)
  values (v_space_name, v_user_id)
  returning id into v_space_id;

  insert into public.family_memberships (family_space_id, user_id, role, status)
  values (v_space_id, v_user_id, 'admin', 'active')
  returning id into v_membership_id;

  insert into public.care_recipients (family_space_id, full_name)
  values (v_space_id, v_recipient_name)
  returning id into v_recipient_id;

  insert into public.care_recipient_relationships (
    family_space_id,
    membership_id,
    care_recipient_id,
    relationship_label
  )
  values (
    v_space_id,
    v_membership_id,
    v_recipient_id,
    v_relationship_label
  );

  return v_space_id;
end;
$$;

comment on function public.create_family_space(text, text, text) is
  'Creates the caller''s profile if missing, the family space, the admin membership, the care recipient and the relationship in one transaction.';

-- Supabase's default privileges grant EXECUTE on new functions to anon and
-- authenticated, so revoke both explicitly; only authenticated may call the RPC.
revoke execute on function public.create_family_space(text, text, text) from public, anon, authenticated;
grant execute on function public.create_family_space(text, text, text) to authenticated, service_role;
