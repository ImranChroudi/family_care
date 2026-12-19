-- Row Level Security for the core tables (Task 3).
-- Access rules follow docs/DATABASE.md section 9:
--   "Members" = active membership in the space (public.is_space_member).
--   "Admin"   = active admin in the space (public.space_role = 'admin').
-- anon gets no access at all; authenticated gets only what the policies need.

alter table public.users enable row level security;
alter table public.family_spaces enable row level security;
alter table public.family_memberships enable row level security;
alter table public.care_recipients enable row level security;
alter table public.care_recipient_relationships enable row level security;

-- ---------------------------------------------------------------------------
-- users: own row only. Other members' names come from family_member_profiles.
-- ---------------------------------------------------------------------------

create policy users_select_own
  on public.users for select to authenticated
  using (id = (select auth.jwt() ->> 'sub'));

create policy users_insert_own
  on public.users for insert to authenticated
  with check (id = (select auth.jwt() ->> 'sub'));

create policy users_update_own
  on public.users for update to authenticated
  using (id = (select auth.jwt() ->> 'sub'))
  with check (id = (select auth.jwt() ->> 'sub'));

-- No delete policy: account deletion is not part of v1.

-- ---------------------------------------------------------------------------
-- family_spaces: members read, admins update. Creation via create_family_space().
-- ---------------------------------------------------------------------------

create policy family_spaces_select_members
  on public.family_spaces for select to authenticated
  using (public.is_space_member(id));

create policy family_spaces_update_admin
  on public.family_spaces for update to authenticated
  using (public.space_role(id) = 'admin')
  with check (public.space_role(id) = 'admin');

-- ---------------------------------------------------------------------------
-- family_memberships: members read, admins manage. No client inserts:
-- joining happens through create_family_space() or the invitation Edge Function.
-- ---------------------------------------------------------------------------

create policy family_memberships_select_members
  on public.family_memberships for select to authenticated
  using (public.is_space_member(family_space_id));

create policy family_memberships_update_admin
  on public.family_memberships for update to authenticated
  using (public.space_role(family_space_id) = 'admin')
  with check (public.space_role(family_space_id) = 'admin');

create policy family_memberships_delete_admin
  on public.family_memberships for delete to authenticated
  using (public.space_role(family_space_id) = 'admin');

-- ---------------------------------------------------------------------------
-- care_recipients: members read, admins write.
-- v1 creates exactly one recipient per space in the app, not in the schema.
-- ---------------------------------------------------------------------------

create policy care_recipients_select_members
  on public.care_recipients for select to authenticated
  using (public.is_space_member(family_space_id));

create policy care_recipients_insert_admin
  on public.care_recipients for insert to authenticated
  with check (public.space_role(family_space_id) = 'admin');

create policy care_recipients_update_admin
  on public.care_recipients for update to authenticated
  using (public.space_role(family_space_id) = 'admin')
  with check (public.space_role(family_space_id) = 'admin');

create policy care_recipients_delete_admin
  on public.care_recipients for delete to authenticated
  using (public.space_role(family_space_id) = 'admin');

-- ---------------------------------------------------------------------------
-- care_recipient_relationships: members read, admins write.
-- ---------------------------------------------------------------------------

create policy care_recipient_relationships_select_members
  on public.care_recipient_relationships for select to authenticated
  using (public.is_space_member(family_space_id));

create policy care_recipient_relationships_insert_admin
  on public.care_recipient_relationships for insert to authenticated
  with check (public.space_role(family_space_id) = 'admin');

create policy care_recipient_relationships_update_admin
  on public.care_recipient_relationships for update to authenticated
  using (public.space_role(family_space_id) = 'admin')
  with check (public.space_role(family_space_id) = 'admin');

create policy care_recipient_relationships_delete_admin
  on public.care_recipient_relationships for delete to authenticated
  using (public.space_role(family_space_id) = 'admin');

-- ---------------------------------------------------------------------------
-- Read-only view: only co-members' id and full_name, never their email.
-- RLS cannot hide columns, so the users table stays readable by its owner
-- only and this view is the single way to see other members' names.
-- ---------------------------------------------------------------------------

create view public.family_member_profiles
with (security_barrier = true) as
select
  u.id as user_id,
  u.full_name
from public.users u
where exists (
  select 1
  from public.family_memberships mine
  join public.family_memberships theirs
    on theirs.family_space_id = mine.family_space_id
  where mine.user_id = (select auth.jwt() ->> 'sub')
    and mine.status = 'active'
    and theirs.user_id = u.id
    and theirs.status = 'active'
);

comment on view public.family_member_profiles is
  'Read-only id and full_name of active members who share a family space with the signed-in user. Emails are never exposed.';

-- ---------------------------------------------------------------------------
-- Privileges: explicit, never relying on the CLI auto-expose default.
-- ---------------------------------------------------------------------------

revoke all on table public.users from anon, authenticated;
revoke all on table public.family_spaces from anon, authenticated;
revoke all on table public.family_memberships from anon, authenticated;
revoke all on table public.care_recipients from anon, authenticated;
revoke all on table public.care_recipient_relationships from anon, authenticated;
revoke all on table public.family_member_profiles from anon, authenticated;

grant select, insert, update on table public.users to authenticated;
grant select, update on table public.family_spaces to authenticated;
grant select, update, delete on table public.family_memberships to authenticated;
grant select, insert, update, delete on table public.care_recipients to authenticated;
grant select, insert, update, delete on table public.care_recipient_relationships to authenticated;
grant select on table public.family_member_profiles to authenticated;

grant select, insert, update, delete on table public.users to service_role;
grant select, insert, update, delete on table public.family_spaces to service_role;
grant select, insert, update, delete on table public.family_memberships to service_role;
grant select, insert, update, delete on table public.care_recipients to service_role;
grant select, insert, update, delete on table public.care_recipient_relationships to service_role;
grant select on table public.family_member_profiles to service_role;
