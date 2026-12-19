-- create_family_space() contract:
--   user id comes from the token sub claim, never a parameter,
--   creates profile if missing, the space, admin membership, recipient, relationship,
--   existing profiles are not overwritten, bad input is rejected atomically.
begin;

create extension if not exists pgtap with schema extensions;

select plan(23);

-- Existing profile must not be overwritten by a later create_family_space call.
insert into public.users (id, full_name, email) values
  ('user_test_existing', 'Original Name', 'existing@example.test');

-- Anonymous callers have no EXECUTE privilege --------------------------------
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';

select throws_ok(
  $$ select public.create_family_space('Anon Space', 'Anon Dad', 'Dad') $$,
  '42501',
  'permission denied for function create_family_space',
  'anon cannot call create_family_space'
);

-- New signed-in user: full creation in one call ------------------------------
reset role;
set local request.jwt.claims = '{}';
set local role authenticated;
set local request.jwt.claims = '{"sub":"user_test_new_alice","role":"authenticated","email":"new.alice@example.test","full_name":"New Alice"}';

select lives_ok(
  $$ select public.create_family_space('New Family', 'New Dad', 'Dad') $$,
  'signed-in user can create a family space'
);

reset role;
set local request.jwt.claims = '{}';

select results_eq(
  $$ select full_name || '|' || email from public.users where id = 'user_test_new_alice' $$,
  array['New Alice|new.alice@example.test'],
  'profile is created from the email and full_name token claims'
);

select results_eq(
  $$ select name || '|' || created_by_user_id from public.family_spaces
     where created_by_user_id = 'user_test_new_alice' $$,
  array['New Family|user_test_new_alice'],
  'space is created with the token sub as creator'
);

select results_eq(
  $$ select role::text || '|' || status::text from public.family_memberships
     where user_id = 'user_test_new_alice' $$,
  array['admin|active'],
  'creator gets an active admin membership'
);

select results_eq(
  $$ select c.full_name || '|' || c.time_zone
     from public.care_recipients c
     join public.family_spaces s on s.id = c.family_space_id
     where s.created_by_user_id = 'user_test_new_alice' $$,
  array['New Dad|Africa/Casablanca'],
  'care recipient is created with the default time zone'
);

select results_eq(
  $$ select r.relationship_label
     from public.care_recipient_relationships r
     join public.family_spaces s on s.id = r.family_space_id
     where s.created_by_user_id = 'user_test_new_alice' $$,
  array['Dad'],
  'relationship is created with the provided label'
);

select results_eq(
  $$ select count(*) from public.family_spaces
     where created_by_user_id = 'user_test_new_alice' $$,
  array[1::bigint],
  'create_family_space creates exactly one space'
);

select results_eq(
  $$ select count(*) from public.family_memberships
     where user_id = 'user_test_new_alice' $$,
  array[1::bigint],
  'create_family_space creates exactly one membership'
);

select results_eq(
  $$ select count(*)
     from public.care_recipients c
     join public.family_spaces s on s.id = c.family_space_id
     where s.created_by_user_id = 'user_test_new_alice' $$,
  array[1::bigint],
  'create_family_space creates exactly one care recipient'
);

select results_eq(
  $$ select count(*)
     from public.care_recipient_relationships r
     join public.family_spaces s on s.id = r.family_space_id
     where s.created_by_user_id = 'user_test_new_alice' $$,
  array[1::bigint],
  'create_family_space creates exactly one relationship'
);

select results_eq(
  $$ select (r.membership_id = m.id and r.care_recipient_id = c.id)
     from public.care_recipient_relationships r
     join public.family_memberships m on m.user_id = 'user_test_new_alice'
     join public.care_recipients c on c.family_space_id = r.family_space_id
     join public.family_spaces s on s.id = r.family_space_id
     where s.created_by_user_id = 'user_test_new_alice' $$,
  array[true],
  'relationship links the creator membership to the created recipient'
);

-- Existing profile is reused untouched, without needing profile claims -------
set local role authenticated;
set local request.jwt.claims = '{"sub":"user_test_existing","role":"authenticated"}';

select lives_ok(
  $$ select public.create_family_space('Existing Space', 'Existing Recipient', 'Parent') $$,
  'a user with an existing profile can create a space without profile claims'
);

reset role;
set local request.jwt.claims = '{}';

select results_eq(
  $$ select full_name || '|' || email from public.users where id = 'user_test_existing' $$,
  array['Original Name|existing@example.test'],
  'existing profile is not overwritten'
);

select results_eq(
  $$ select created_by_user_id from public.family_spaces where name = 'Existing Space' $$,
  array['user_test_existing'],
  'new space belongs to the token user with an existing profile'
);

-- Missing claims and missing sub are rejected ---------------------------------
set local role authenticated;
set local request.jwt.claims = '{"sub":"user_test_noclaims","role":"authenticated"}';

select throws_ok(
  $$ select public.create_family_space('No Claims', 'Recipient', 'Dad') $$,
  '22023',
  'create_family_space needs the email and full_name claims in the Clerk session token',
  'new user without email and full_name claims is rejected'
);

set local request.jwt.claims = '{"role":"authenticated"}';

select throws_ok(
  $$ select public.create_family_space('No Sub', 'Recipient', 'Dad') $$,
  '28000',
  'create_family_space requires a signed-in Clerk user',
  'token without a sub claim is rejected'
);

-- Blank and overlong inputs are rejected --------------------------------------
set local request.jwt.claims = '{"sub":"user_test_blank","role":"authenticated","email":"blank@example.test","full_name":"Blank User"}';

select throws_ok(
  $$ select public.create_family_space('   ', 'Recipient', 'Dad') $$,
  '22023',
  'space_name must not be blank',
  'blank space name is rejected'
);

select throws_ok(
  $$ select public.create_family_space('Blank Space', '   ', 'Dad') $$,
  '22023',
  'recipient_name must not be blank',
  'blank recipient name is rejected'
);

select throws_ok(
  $$ select public.create_family_space('Blank Space', 'Recipient', '') $$,
  '22023',
  'relationship_label must not be blank',
  'blank relationship label is rejected'
);

select throws_ok(
  format(
    $$ select public.create_family_space(%L, 'Recipient', 'Dad') $$,
    repeat('a', 201)
  ),
  '22023',
  'space_name, recipient_name and relationship_label must be 200 characters or fewer',
  'names longer than 200 characters are rejected'
);

reset role;
set local request.jwt.claims = '{}';

select is_empty(
  $$ select 1 from public.family_spaces where created_by_user_id = 'user_test_blank' $$,
  'rejected calls create no family space'
);

select is_empty(
  $$ select 1 from public.users where id in ('user_test_noclaims', 'user_test_blank') $$,
  'rejected calls create no user profile'
);

select * from finish();
rollback;
