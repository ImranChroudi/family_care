-- Integrity rules for the core tables:
--   last active admin rule,
--   cross-space linking fails through composite foreign keys,
--   same-space linking succeeds,
--   updated_at trigger stamps updates.
begin;

create extension if not exists pgtap with schema extensions;

select plan(13);

-- Fixtures as postgres --------------------------------------------------------
insert into public.users (id, full_name, email) values
  ('user_test_admin1', 'Admin One', 'admin1.test@example.test'),
  ('user_test_admin2', 'Admin Two', 'admin2.test@example.test'),
  ('user_test_bob', 'Bob Member', 'bob.member@example.test');

insert into public.family_spaces (id, name, created_by_user_id) values
  ('33333333-3333-4333-8333-333333333331', 'Space A', 'user_test_admin1'),
  ('33333333-3333-4333-8333-333333333332', 'Space B', 'user_test_bob');

-- Space A has one active admin; space B has one active admin.
insert into public.family_memberships (id, family_space_id, user_id, role, status) values
  ('dddddddd-0000-4000-8000-000000000001', '33333333-3333-4333-8333-333333333331', 'user_test_admin1', 'admin', 'active'),
  ('dddddddd-0000-4000-8000-000000000002', '33333333-3333-4333-8333-333333333332', 'user_test_bob', 'admin', 'active');

insert into public.care_recipients (id, family_space_id, full_name) values
  ('eeeeeeee-0000-4000-8000-000000000001', '33333333-3333-4333-8333-333333333331', 'Recipient A'),
  ('eeeeeeee-0000-4000-8000-000000000002', '33333333-3333-4333-8333-333333333332', 'Recipient B');

-- Last active admin rule ------------------------------------------------------
select throws_ok(
  $$ update public.family_memberships set role = 'caregiver'
     where id = 'dddddddd-0000-4000-8000-000000000001' $$,
  '23514',
  'family space 33333333-3333-4333-8333-333333333331 must keep at least one active admin',
  'last active admin cannot be demoted'
);

select throws_ok(
  $$ update public.family_memberships set status = 'suspended'
     where id = 'dddddddd-0000-4000-8000-000000000001' $$,
  '23514',
  'family space 33333333-3333-4333-8333-333333333331 must keep at least one active admin',
  'last active admin cannot be suspended'
);

select throws_ok(
  $$ delete from public.family_memberships
     where id = 'dddddddd-0000-4000-8000-000000000001' $$,
  '23514',
  'family space 33333333-3333-4333-8333-333333333331 must keep at least one active admin',
  'last active admin cannot be deleted'
);

select throws_ok(
  $$ update public.family_memberships set family_space_id = '33333333-3333-4333-8333-333333333332'
     where id = 'dddddddd-0000-4000-8000-000000000001' $$,
  '23514',
  'family space 33333333-3333-4333-8333-333333333331 must keep at least one active admin',
  'last active admin cannot be moved to another space'
);

select throws_ok(
  $$ insert into public.family_memberships (family_space_id, user_id, role)
     values ('33333333-3333-4333-8333-333333333331', 'user_test_admin1', 'caregiver') $$,
  '23505',
  null,
  'a user cannot have two memberships in the same space'
);

-- Adding a second admin lets one of them step down.
select lives_ok(
  $$ insert into public.family_memberships (id, family_space_id, user_id, role, status)
     values ('dddddddd-0000-4000-8000-000000000003', '33333333-3333-4333-8333-333333333331', 'user_test_admin2', 'admin', 'active') $$,
  'a second active admin can be added'
);

select lives_ok(
  $$ update public.family_memberships set role = 'caregiver'
     where id = 'dddddddd-0000-4000-8000-000000000001' $$,
  'an admin can be demoted while another active admin remains'
);

select throws_ok(
  $$ update public.family_memberships set role = 'caregiver'
     where id = 'dddddddd-0000-4000-8000-000000000003' $$,
  '23514',
  'family space 33333333-3333-4333-8333-333333333331 must keep at least one active admin',
  'the remaining last active admin still cannot be demoted'
);

-- Cross-space linking ---------------------------------------------------------
-- Recipient from space B linked with space A and a space A membership.
select throws_ok(
  $$ insert into public.care_recipient_relationships (
       family_space_id, membership_id, care_recipient_id, relationship_label
     ) values (
       '33333333-3333-4333-8333-333333333331',
       'dddddddd-0000-4000-8000-000000000003',
       'eeeeeeee-0000-4000-8000-000000000002',
       'Dad'
     ) $$,
  '23503',
  null,
  'a relationship cannot link a care recipient from another space'
);

-- Membership from space B linked with space A and a space A recipient.
select throws_ok(
  $$ insert into public.care_recipient_relationships (
       family_space_id, membership_id, care_recipient_id, relationship_label
     ) values (
       '33333333-3333-4333-8333-333333333331',
       'dddddddd-0000-4000-8000-000000000002',
       'eeeeeeee-0000-4000-8000-000000000001',
       'Dad'
     ) $$,
  '23503',
  null,
  'a relationship cannot link a membership from another space'
);

select lives_ok(
  $$ insert into public.care_recipient_relationships (
       family_space_id, membership_id, care_recipient_id, relationship_label
     ) values (
       '33333333-3333-4333-8333-333333333331',
       'dddddddd-0000-4000-8000-000000000003',
       'eeeeeeee-0000-4000-8000-000000000001',
       'Parent'
     ) $$,
  'a same-space relationship links successfully'
);

-- The same cross-space attempt as a signed-in admin of space A: RLS passes,
-- the composite foreign key still rejects it.
set local role authenticated;
set local request.jwt.claims = '{"sub":"user_test_admin2","role":"authenticated"}';

select throws_ok(
  $$ insert into public.care_recipient_relationships (
       family_space_id, membership_id, care_recipient_id, relationship_label
     ) values (
       '33333333-3333-4333-8333-333333333331',
       'dddddddd-0000-4000-8000-000000000003',
       'eeeeeeee-0000-4000-8000-000000000002',
       'Other'
     ) $$,
  '23503',
  null,
  'an authenticated admin still cannot link a recipient from another space'
);

reset role;
set local request.jwt.claims = '{}';

-- updated_at trigger ----------------------------------------------------------
set local session_replication_role = replica;
update public.family_spaces
  set updated_at = '2000-01-01T00:00:00Z'
  where id = '33333333-3333-4333-8333-333333333331';
set local session_replication_role = origin;

update public.family_spaces
  set name = 'Space A Renamed'
  where id = '33333333-3333-4333-8333-333333333331';

select ok(
  (
    select updated_at > '2000-01-01T00:00:00Z'::timestamptz
    from public.family_spaces
    where id = '33333333-3333-4333-8333-333333333331'
  ),
  'updated_at trigger stamps rows on update'
);

select * from finish();
rollback;
