-- Access rules from docs/DATABASE.md section 9:
--   outsider cannot read or write any core row,
--   caregiver cannot manage members or admin-only tables,
--   care_recipient role cannot write anything,
--   members see only their own users row and co-members' names via the view.
begin;

create extension if not exists pgtap with schema extensions;

select plan(63);

-- Fixtures as postgres (table owner bypasses RLS) -----------------------------
insert into public.users (id, full_name, email) values
  ('user_test_alice', 'Alice Test', 'alice.test@example.test'),
  ('user_test_bob', 'Bob Test', 'bob.test@example.test'),
  ('user_test_dad', 'Dad Test', 'dad.test@example.test'),
  ('user_test_eve', 'Eve Outsider', 'eve.test@example.test');

insert into public.family_spaces (id, name, created_by_user_id) values
  ('11111111-1111-4111-8111-111111111111', 'Test Family', 'user_test_alice');

insert into public.family_memberships (id, family_space_id, user_id, role, status) values
  ('aaaaaaaa-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 'user_test_alice', 'admin', 'active'),
  ('aaaaaaaa-0000-4000-8000-000000000002', '11111111-1111-4111-8111-111111111111', 'user_test_bob', 'caregiver', 'active'),
  ('aaaaaaaa-0000-4000-8000-000000000003', '11111111-1111-4111-8111-111111111111', 'user_test_dad', 'care_recipient', 'active');

insert into public.care_recipients (id, family_space_id, full_name) values
  ('bbbbbbbb-0000-4000-8000-000000000001', '11111111-1111-4111-8111-111111111111', 'Test Recipient');

insert into public.care_recipient_relationships (
  family_space_id, membership_id, care_recipient_id, relationship_label
) values
  ('11111111-1111-4111-8111-111111111111', 'aaaaaaaa-0000-4000-8000-000000000001', 'bbbbbbbb-0000-4000-8000-000000000001', 'Dad'),
  ('11111111-1111-4111-8111-111111111111', 'aaaaaaaa-0000-4000-8000-000000000002', 'bbbbbbbb-0000-4000-8000-000000000001', 'Parent');

-- ============================================================================
-- anon: signed-out caller gets nothing at all
-- ============================================================================
set local role anon;
set local request.jwt.claims = '{"role":"anon"}';

select throws_ok(
  'select 1 from public.family_spaces',
  '42501',
  'permission denied for table family_spaces',
  'anon: no privileges on family_spaces'
);
select throws_ok(
  'select 1 from public.family_member_profiles',
  '42501',
  'permission denied for view family_member_profiles',
  'anon: no privileges on family_member_profiles'
);

-- ============================================================================
-- Eve: signed-in outsider, member of no space
-- ============================================================================
set local role authenticated;
set local request.jwt.claims = '{"sub":"user_test_eve","role":"authenticated"}';

select is_empty(
  'select 1 from public.family_spaces',
  'outsider: cannot read any family space'
);
select is_empty(
  'select 1 from public.family_memberships',
  'outsider: cannot read any membership'
);
select is_empty(
  'select 1 from public.care_recipients',
  'outsider: cannot read any care recipient'
);
select is_empty(
  'select 1 from public.care_recipient_relationships',
  'outsider: cannot read any relationship'
);
select is_empty(
  'select 1 from public.family_member_profiles',
  'outsider: cannot read member names from the view'
);
select results_eq(
  'select count(*) from public.users',
  array[1::bigint],
  'outsider: sees only their own users row'
);
select is(
  public.is_space_member('11111111-1111-4111-8111-111111111111'),
  false,
  'outsider: is_space_member is false for another space'
);
select is(
  public.space_role('11111111-1111-4111-8111-111111111111'),
  null::public.member_role,
  'outsider: space_role is null for another space'
);

select throws_ok(
  $$ insert into public.care_recipients (family_space_id, full_name)
     values ('11111111-1111-4111-8111-111111111111', 'Injected') $$,
  '42501',
  'new row violates row-level security policy for table "care_recipients"',
  'outsider: cannot add a care recipient'
);
select throws_ok(
  $$ insert into public.family_memberships (family_space_id, user_id, role)
     values ('11111111-1111-4111-8111-111111111111', 'user_test_eve', 'admin') $$,
  '42501',
  'permission denied for table family_memberships',
  'outsider: cannot add themselves to a membership'
);
select throws_ok(
  $$ insert into public.family_spaces (name, created_by_user_id)
     values ('Injected Space', 'user_test_eve') $$,
  '42501',
  'permission denied for table family_spaces',
  'outsider: cannot create a family space directly'
);
select is_empty(
  $$ update public.family_spaces set name = 'Hacked'
     where id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'outsider: cannot update a family space'
);
select is_empty(
  $$ update public.care_recipients set full_name = 'Hacked'
     where id = 'bbbbbbbb-0000-4000-8000-000000000001' returning 1 $$,
  'outsider: cannot update a care recipient'
);
select is_empty(
  $$ update public.care_recipient_relationships set relationship_label = 'Hacked'
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'outsider: cannot update a relationship'
);
select is_empty(
  $$ update public.family_memberships set status = 'removed'
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'outsider: cannot update memberships'
);
select is_empty(
  $$ delete from public.family_memberships
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'outsider: cannot remove memberships'
);
select is_empty(
  $$ update public.users set full_name = 'Hacked'
     where id = 'user_test_alice' returning 1 $$,
  'outsider: cannot update another user profile'
);
select throws_ok(
  $$ delete from public.users where id = 'user_test_alice' $$,
  '42501',
  'permission denied for table users',
  'outsider: cannot delete another user profile'
);
select throws_ok(
  $$ insert into public.users (id, full_name, email)
     values ('user_test_alice', 'Fake Alice', 'fake.alice@example.test') $$,
  '42501',
  'new row violates row-level security policy for table "users"',
  'outsider: cannot insert a profile for another user id'
);
select throws_ok(
  $$ insert into public.care_recipient_relationships (
       family_space_id, membership_id, care_recipient_id, relationship_label
     ) values (
       '11111111-1111-4111-8111-111111111111',
       'aaaaaaaa-0000-4000-8000-000000000001',
       'bbbbbbbb-0000-4000-8000-000000000001',
       'Injected'
     ) $$,
  '42501',
  'new row violates row-level security policy for table "care_recipient_relationships"',
  'outsider: cannot add a relationship'
);
select is_empty(
  $$ delete from public.care_recipient_relationships
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'outsider: cannot delete relationships'
);

-- ============================================================================
-- Bob: caregiver in the space (can read, cannot manage members or admin tables)
-- ============================================================================
set local request.jwt.claims = '{"sub":"user_test_bob","role":"authenticated"}';

select results_eq(
  $$ select count(*) from public.family_spaces
     where id = '11111111-1111-4111-8111-111111111111' $$,
  array[1::bigint],
  'caregiver: can read the space'
);
select results_eq(
  $$ select count(*) from public.family_memberships
     where family_space_id = '11111111-1111-4111-8111-111111111111' $$,
  array[3::bigint],
  'caregiver: can read the members of the space'
);
select results_eq(
  $$ select count(*) from public.care_recipients
     where family_space_id = '11111111-1111-4111-8111-111111111111' $$,
  array[1::bigint],
  'caregiver: can read the care recipient'
);
select results_eq(
  $$ select count(*) from public.care_recipient_relationships
     where family_space_id = '11111111-1111-4111-8111-111111111111' $$,
  array[2::bigint],
  'caregiver: can read the relationships'
);
select is_empty(
  $$ update public.family_spaces set name = 'Caregiver Edit'
     where id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'caregiver: cannot update the family space'
);
select is_empty(
  $$ update public.care_recipients set full_name = 'Caregiver Edit'
     where id = 'bbbbbbbb-0000-4000-8000-000000000001' returning 1 $$,
  'caregiver: cannot update the care recipient'
);
select is_empty(
  $$ update public.care_recipient_relationships set relationship_label = 'Caregiver Edit'
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'caregiver: cannot update relationships'
);
select throws_ok(
  $$ insert into public.care_recipients (family_space_id, full_name)
     values ('11111111-1111-4111-8111-111111111111', 'Caregiver Added') $$,
  '42501',
  'new row violates row-level security policy for table "care_recipients"',
  'caregiver: cannot add a care recipient'
);
select is_empty(
  $$ delete from public.care_recipients
     where id = 'bbbbbbbb-0000-4000-8000-000000000001' returning 1 $$,
  'caregiver: cannot delete the care recipient'
);
select is_empty(
  $$ delete from public.care_recipient_relationships
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'caregiver: cannot delete relationships'
);
select is_empty(
  $$ update public.family_memberships set role = 'admin'
     where id = 'aaaaaaaa-0000-4000-8000-000000000002' returning 1 $$,
  'caregiver: cannot change memberships (including their own role)'
);
select is_empty(
  $$ delete from public.family_memberships
     where id = 'aaaaaaaa-0000-4000-8000-000000000003' returning 1 $$,
  'caregiver: cannot remove members'
);
select throws_ok(
  $$ insert into public.family_memberships (family_space_id, user_id, role)
     values ('11111111-1111-4111-8111-111111111111', 'user_test_eve', 'caregiver') $$,
  '42501',
  'permission denied for table family_memberships',
  'caregiver: cannot add members directly'
);
select results_eq(
  $$ update public.users set full_name = 'Bob Updated'
     where id = 'user_test_bob' returning 1 $$,
  array[1],
  'caregiver: can update their own profile row'
);
select results_eq(
  'select count(*) from public.users',
  array[1::bigint],
  'caregiver: users table exposes only their own row'
);
select is_empty(
  $$ select 1 from public.users where id = 'user_test_alice' $$,
  'caregiver: cannot read another user email from users'
);
select results_eq(
  'select full_name from public.family_member_profiles order by full_name',
  array['Alice Test', 'Bob Updated', 'Dad Test'],
  'caregiver: view exposes names of active co-members only'
);
select throws_ok(
  'select email from public.family_member_profiles',
  '42703',
  'column "email" does not exist',
  'view does not expose email'
);

-- ============================================================================
-- Dad: care_recipient role (can read, cannot write anything)
-- ============================================================================
set local request.jwt.claims = '{"sub":"user_test_dad","role":"authenticated"}';

select results_eq(
  $$ select count(*) from public.family_spaces
     where id = '11111111-1111-4111-8111-111111111111' $$,
  array[1::bigint],
  'care recipient: can read the space'
);
select results_eq(
  $$ select count(*) from public.family_memberships
     where family_space_id = '11111111-1111-4111-8111-111111111111' $$,
  array[3::bigint],
  'care recipient: can read the members'
);
select results_eq(
  $$ select count(*) from public.care_recipients
     where family_space_id = '11111111-1111-4111-8111-111111111111' $$,
  array[1::bigint],
  'care recipient: can read the care recipient'
);
select results_eq(
  $$ select count(*) from public.care_recipient_relationships
     where family_space_id = '11111111-1111-4111-8111-111111111111' $$,
  array[2::bigint],
  'care recipient: can read the relationships'
);
select is_empty(
  $$ update public.family_spaces set name = 'Recipient Edit'
     where id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'care recipient: cannot update the family space'
);
select is_empty(
  $$ update public.care_recipients set full_name = 'Recipient Edit'
     where id = 'bbbbbbbb-0000-4000-8000-000000000001' returning 1 $$,
  'care recipient: cannot update the care recipient'
);
select throws_ok(
  $$ insert into public.care_recipients (family_space_id, full_name)
     values ('11111111-1111-4111-8111-111111111111', 'Recipient Added') $$,
  '42501',
  'new row violates row-level security policy for table "care_recipients"',
  'care recipient: cannot add a care recipient'
);
select is_empty(
  $$ delete from public.care_recipients
     where id = 'bbbbbbbb-0000-4000-8000-000000000001' returning 1 $$,
  'care recipient: cannot delete the care recipient'
);
select is_empty(
  $$ update public.family_memberships set status = 'suspended'
     where id = 'aaaaaaaa-0000-4000-8000-000000000002' returning 1 $$,
  'care recipient: cannot update memberships'
);
select is_empty(
  $$ update public.care_recipient_relationships set relationship_label = 'Recipient Edit'
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'care recipient: cannot update relationships'
);
select is_empty(
  $$ delete from public.care_recipient_relationships
     where family_space_id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  'care recipient: cannot delete relationships'
);
select throws_ok(
  $$ insert into public.care_recipient_relationships (
       family_space_id, membership_id, care_recipient_id, relationship_label
     ) values (
       '11111111-1111-4111-8111-111111111111',
       'aaaaaaaa-0000-4000-8000-000000000003',
       'bbbbbbbb-0000-4000-8000-000000000001',
       'Self'
     ) $$,
  '42501',
  'new row violates row-level security policy for table "care_recipient_relationships"',
  'care recipient: cannot add relationships'
);
select results_eq(
  'select count(*) from public.users',
  array[1::bigint],
  'care recipient: users table exposes only their own row'
);
select results_eq(
  $$ select full_name from public.users where id = 'user_test_dad' $$,
  array['Dad Test'],
  'care recipient: can read their own profile'
);
select results_eq(
  'select full_name from public.family_member_profiles order by full_name',
  array['Alice Test', 'Bob Updated', 'Dad Test'],
  'care recipient: view exposes names of active co-members only'
);

-- ============================================================================
-- Alice: admin (can manage the space, members, recipients, relationships)
-- ============================================================================
set local request.jwt.claims = '{"sub":"user_test_alice","role":"authenticated"}';

select results_eq(
  $$ update public.family_spaces set name = 'Renamed Family'
     where id = '11111111-1111-4111-8111-111111111111' returning 1 $$,
  array[1],
  'admin: can update the family space'
);
select results_eq(
  $$ update public.care_recipients set full_name = 'Recipient Updated'
     where id = 'bbbbbbbb-0000-4000-8000-000000000001' returning 1 $$,
  array[1],
  'admin: can update the care recipient'
);
select results_eq(
  $$ update public.care_recipient_relationships set relationship_label = 'Father'
     where membership_id = 'aaaaaaaa-0000-4000-8000-000000000001' returning 1 $$,
  array[1],
  'admin: can update a relationship'
);
select results_eq(
  $$ update public.family_memberships set status = 'suspended'
     where id = 'aaaaaaaa-0000-4000-8000-000000000002' returning 1 $$,
  array[1],
  'admin: can manage a non-admin membership'
);
select results_eq(
  $$ delete from public.care_recipient_relationships
     where membership_id = 'aaaaaaaa-0000-4000-8000-000000000002' returning 1 $$,
  array[1],
  'admin: can delete a relationship'
);
select results_eq(
  $$ delete from public.family_memberships
     where id = 'aaaaaaaa-0000-4000-8000-000000000002' returning 1 $$,
  array[1],
  'admin: can remove a non-admin membership'
);
select lives_ok(
  $$ insert into public.care_recipients (family_space_id, full_name)
     values ('11111111-1111-4111-8111-111111111111', 'Second Recipient') $$,
  'admin: can add a care recipient (schema allows several; v1 app creates one)'
);

select * from finish();
rollback;
