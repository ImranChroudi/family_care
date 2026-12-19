-- Core enums and tables for FamilyCare v1 (Task 3).
-- Auth is Clerk only: public.users.id is the Clerk user id (text), never a uuid.
-- Every child table carries family_space_id and links to parents through
-- composite (family_space_id, id) foreign keys so rows from two different
-- family spaces can never be linked together.

-- ---------------------------------------------------------------------------
-- Enum types (docs/DATABASE.md section 8)
-- ---------------------------------------------------------------------------

create type public.member_role as enum ('admin', 'caregiver', 'care_recipient');
create type public.member_status as enum ('active', 'suspended', 'removed');
create type public.invitation_status as enum ('pending', 'accepted', 'expired', 'revoked');
create type public.medication_status as enum ('active', 'paused', 'ended');
create type public.recurrence_type as enum ('daily', 'weekdays');
create type public.dose_status as enum ('pending', 'taken', 'unconfirmed');
create type public.task_status as enum ('open', 'done', 'cancelled');
create type public.appointment_status as enum ('scheduled', 'completed', 'cancelled');
create type public.record_category as enum ('prescription', 'doctor_note', 'medical_history', 'other');
create type public.notification_type as enum ('medication', 'task', 'appointment', 'invitation');
create type public.notification_channel as enum ('in_app', 'email', 'push');

-- ---------------------------------------------------------------------------
-- Profiles
-- ---------------------------------------------------------------------------

-- One row per Clerk user. The id IS the Clerk user id (for example user_2abc...).
create table public.users (
  id text primary key,
  full_name text not null,
  email text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint users_email_key unique (email)
);

comment on table public.users is
  'Profile row for each Clerk user. id is the Clerk user id from the JWT sub claim.';

-- ---------------------------------------------------------------------------
-- Family spaces and memberships
-- ---------------------------------------------------------------------------

create table public.family_spaces (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  created_by_user_id text not null references public.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index family_spaces_created_by_user_id_idx
  on public.family_spaces (created_by_user_id);

create table public.family_memberships (
  id uuid primary key default gen_random_uuid(),
  family_space_id uuid not null references public.family_spaces (id),
  user_id text not null references public.users (id),
  role public.member_role not null,
  status public.member_status not null default 'active',
  joined_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- One membership per user per space.
  constraint family_memberships_space_user_key unique (family_space_id, user_id),
  -- Target of composite (family_space_id, membership_id) foreign keys.
  constraint family_memberships_space_id_key unique (family_space_id, id)
);

create index family_memberships_user_id_idx
  on public.family_memberships (user_id);

-- ---------------------------------------------------------------------------
-- Care recipients and relationships
-- ---------------------------------------------------------------------------

create table public.care_recipients (
  id uuid primary key default gen_random_uuid(),
  family_space_id uuid not null references public.family_spaces (id),
  full_name text not null,
  date_of_birth date,
  time_zone text not null default 'Africa/Casablanca',
  linked_user_id text references public.users (id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Target of composite (family_space_id, care_recipient_id) foreign keys.
  constraint care_recipients_space_id_key unique (family_space_id, id)
);

create index care_recipients_linked_user_id_idx
  on public.care_recipients (linked_user_id);

-- The relationship label ("Dad", "Mom", ...) is per family member.
create table public.care_recipient_relationships (
  family_space_id uuid not null,
  membership_id uuid not null,
  care_recipient_id uuid not null,
  relationship_label text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (membership_id, care_recipient_id),
  constraint care_recipient_relationships_membership_fkey
    foreign key (family_space_id, membership_id)
    references public.family_memberships (family_space_id, id),
  constraint care_recipient_relationships_recipient_fkey
    foreign key (family_space_id, care_recipient_id)
    references public.care_recipients (family_space_id, id)
);

create index care_recipient_relationships_recipient_idx
  on public.care_recipient_relationships (family_space_id, care_recipient_id);

create index care_recipient_relationships_membership_idx
  on public.care_recipient_relationships (family_space_id, membership_id);
