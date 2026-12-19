-- Fictional local development data only.
-- Never put real medical information, real names or real emails in this file.
-- It runs on `supabase db reset` (local only) and is never pushed to a hosted project.

-- ---------------------------------------------------------------------------
-- Users (Clerk-style text ids)
-- ---------------------------------------------------------------------------

insert into public.users (id, full_name, email) values
  ('user_seed_alice', 'Alice Example', 'alice@example.test'),
  ('user_seed_bob', 'Bob Example', 'bob@example.test'),
  ('user_seed_dad', 'Omar Example', 'omar@example.test'),
  ('user_seed_outsider', 'Nora Outsider', 'nora@example.test')
on conflict (id) do nothing;

-- ---------------------------------------------------------------------------
-- One family space with three members and one outsider who belongs to nothing
-- ---------------------------------------------------------------------------

insert into public.family_spaces (id, name, created_by_user_id) values
  ('0f000000-0000-4000-8000-000000000001', 'Example Family', 'user_seed_alice')
on conflict (id) do nothing;

insert into public.family_memberships (id, family_space_id, user_id, role, status) values
  ('0f000000-0000-4000-8000-000000000101', '0f000000-0000-4000-8000-000000000001', 'user_seed_alice', 'admin', 'active'),
  ('0f000000-0000-4000-8000-000000000102', '0f000000-0000-4000-8000-000000000001', 'user_seed_bob', 'caregiver', 'active'),
  ('0f000000-0000-4000-8000-000000000103', '0f000000-0000-4000-8000-000000000001', 'user_seed_dad', 'care_recipient', 'active')
on conflict (id) do nothing;

insert into public.care_recipients (id, family_space_id, full_name, date_of_birth, time_zone, linked_user_id) values
  ('0f000000-0000-4000-8000-000000000201', '0f000000-0000-4000-8000-000000000001', 'Omar Example', '1948-04-12', 'Africa/Casablanca', 'user_seed_dad')
on conflict (id) do nothing;

insert into public.care_recipient_relationships (
  family_space_id,
  membership_id,
  care_recipient_id,
  relationship_label
) values
  ('0f000000-0000-4000-8000-000000000001', '0f000000-0000-4000-8000-000000000101', '0f000000-0000-4000-8000-000000000201', 'Dad'),
  ('0f000000-0000-4000-8000-000000000001', '0f000000-0000-4000-8000-000000000102', '0f000000-0000-4000-8000-000000000201', 'Parent'),
  ('0f000000-0000-4000-8000-000000000001', '0f000000-0000-4000-8000-000000000103', '0f000000-0000-4000-8000-000000000201', 'Self')
on conflict (membership_id, care_recipient_id) do nothing;
