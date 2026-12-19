-- Schema, enum, view, function and RLS metadata checks for Task 3.
-- Run with: npx supabase test db
begin;

create extension if not exists pgtap with schema extensions;

select plan(22);

-- Tables ---------------------------------------------------------------------
select has_table('public', 'users', 'users table exists');
select has_table('public', 'family_spaces', 'family_spaces table exists');
select has_table('public', 'family_memberships', 'family_memberships table exists');
select has_table('public', 'care_recipients', 'care_recipients table exists');
select has_table('public', 'care_recipient_relationships', 'care_recipient_relationships table exists');

-- Enum types -----------------------------------------------------------------
select is(
  (
    select count(*)::int
    from pg_type t
    join pg_namespace n on n.oid = t.typnamespace
    where n.nspname = 'public'
      and t.typtype = 'e'
      and t.typname in (
        'member_role', 'member_status', 'invitation_status', 'medication_status',
        'recurrence_type', 'dose_status', 'task_status', 'appointment_status',
        'record_category', 'notification_type', 'notification_channel'
      )
  ),
  11,
  'all 11 enum types from DATABASE.md section 8 exist'
);

-- Read-only member name view --------------------------------------------------
select has_view('public', 'family_member_profiles', 'family_member_profiles view exists');
select columns_are(
  'public',
  'family_member_profiles',
  array['user_id', 'full_name'],
  'family_member_profiles exposes only user_id and full_name'
);

-- RLS enabled on every core table --------------------------------------------
select ok(
  (select c.relrowsecurity from pg_class c where c.oid = 'public.users'::regclass),
  'RLS is enabled on users'
);
select ok(
  (select c.relrowsecurity from pg_class c where c.oid = 'public.family_spaces'::regclass),
  'RLS is enabled on family_spaces'
);
select ok(
  (select c.relrowsecurity from pg_class c where c.oid = 'public.family_memberships'::regclass),
  'RLS is enabled on family_memberships'
);
select ok(
  (select c.relrowsecurity from pg_class c where c.oid = 'public.care_recipients'::regclass),
  'RLS is enabled on care_recipients'
);
select ok(
  (select c.relrowsecurity from pg_class c where c.oid = 'public.care_recipient_relationships'::regclass),
  'RLS is enabled on care_recipient_relationships'
);

-- Functions ------------------------------------------------------------------
select has_function('public', 'is_space_member', array['uuid'], 'is_space_member(uuid) exists');
select has_function('public', 'space_role', array['uuid'], 'space_role(uuid) exists');
select has_function(
  'public',
  'create_family_space',
  array['text', 'text', 'text'],
  'create_family_space(text, text, text) exists'
);
select has_trigger(
  'public',
  'family_memberships',
  'family_memberships_enforce_last_active_admin',
  'last active admin trigger exists on family_memberships'
);

select is(
  (
    select count(*)::int
    from pg_trigger
    where not tgisinternal
      and tgname in (
        'users_set_updated_at',
        'family_spaces_set_updated_at',
        'family_memberships_set_updated_at',
        'care_recipients_set_updated_at',
        'care_recipient_relationships_set_updated_at'
      )
  ),
  5,
  'updated_at triggers exist on all five mutable tables'
);

select is(
  (
    select count(*)::int
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where (n.nspname = 'public' and p.proname in ('is_space_member', 'space_role', 'create_family_space'))
       or (n.nspname = 'private' and p.proname in ('set_updated_at', 'enforce_last_active_admin'))
  ),
  5,
  'all five database functions exist'
);

select ok(
  (
    select bool_and(p.prosecdef)
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname in ('is_space_member', 'space_role', 'create_family_space')
  ),
  'is_space_member, space_role and create_family_space are security definer'
);

select ok(
  not exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where (
      (n.nspname = 'public' and p.proname in ('is_space_member', 'space_role', 'create_family_space'))
      or (n.nspname = 'private' and p.proname in ('set_updated_at', 'enforce_last_active_admin'))
    )
      and not (coalesce(p.proconfig, array[]::text[]) @> array['search_path=""'])
  ),
  'all five functions pin an empty search_path'
);

select is(
  (
    select count(*)::int
    from pg_policies
    where schemaname = 'public'
      and tablename in (
        'users', 'family_spaces', 'family_memberships',
        'care_recipients', 'care_recipient_relationships'
      )
  ),
  16,
  'exactly the expected 16 RLS policies exist on the core tables'
);

select * from finish();
rollback;
