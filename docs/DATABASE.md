# FamilyCare - Database Design (Supabase Postgres + Clerk)

> Status: proposed schema for v1. The project is greenfield: no database exists yet.
> Read this file before any database, migration, RLS, or repository work. Do not invent tables or columns that are not listed here. If something is missing, ask first.

## 1. Core conventions

- **Database:** Supabase Postgres. All schema changes go through versioned SQL files in `supabase/migrations/`.
- **Auth:** Clerk. Supabase Auth is not used. The signed-in user's id is read from the Clerk token: `(select auth.jwt()->>'sub')`.
- **User ids are `text`** (Clerk ids like `user_2abc...`), never `uuid`. Never use `auth.uid()`.
- **All other ids are `uuid`**, primary key, `default gen_random_uuid()`.
- Every table has `created_at timestamptz not null default now()`. Mutable tables also have `updated_at` (set by a trigger).
- **Row Level Security is enabled on every table.** No table exists without policies.
- **Same-space integrity:** every child table that belongs to a family space has its own `family_space_id`. Parent tables have `unique (family_space_id, id)` and children use a **composite foreign key** `(family_space_id, parent_id)`. This makes it impossible to link records from two different family spaces.
- **Time:** store instants as `timestamptz` (UTC). Store local schedule times (`time`) together with the care recipient's `time_zone` (for example `Africa/Casablanca`).
- **Enums** are Postgres enum types (listed in section 8).
- Never store passwords. Clerk owns credentials and email verification.

## 2. Relationship map

```mermaid
erDiagram
  users ||--o{ family_spaces : creates
  users ||--o{ family_memberships : joins
  family_spaces ||--o{ family_memberships : contains
  family_spaces ||--o{ care_recipients : manages
  users |o--o| care_recipients : linked_account
  family_spaces ||--o{ invitations : sends
  family_memberships ||--o{ invitations : invited_by
  family_memberships ||--o{ care_recipient_relationships : defines
  care_recipients ||--o{ care_recipient_relationships : relates
  family_memberships ||--o{ membership_permissions : has
  care_recipients ||--o{ medications : receives
  medications ||--o{ medication_schedules : has
  medications ||--o{ medication_caregivers : assigned
  family_memberships ||--o{ medication_caregivers : cares_for
  medication_schedules ||--o{ dose_occurrences : schedules
  medications ||--o{ dose_occurrences : generates
  users |o--o{ dose_occurrences : confirms
  care_recipients ||--o{ tasks : concerns
  family_memberships |o--o{ tasks : assigned_to
  appointments |o--o{ tasks : related_to
  care_recipients ||--o{ appointments : attends
  appointments ||--o{ appointment_caregivers : has
  family_memberships ||--o{ appointment_caregivers : accompanies
  appointments |o--o{ health_records : produces
  care_recipients ||--o{ health_records : owns
  health_records ||--o{ health_record_files : attaches
  files ||--o{ health_record_files : linked
  family_spaces ||--o{ files : stores
  users ||--o{ notifications : receives
  family_spaces ||--o{ notifications : generates
  users ||--o{ notification_preferences : configures
  family_spaces ||--o{ audit_events : records
  users |o--o{ audit_events : performs
```

A **family space** is the shared care environment. The schema allows several care recipients per space, but **v1 creates exactly one**. Enforce that in the app, not in the schema.

## 3. Accounts and family

### `users`
A profile row for each Clerk user. The id **is** the Clerk user id.

| Column | Type | Notes |
|---|---|---|
| `id` | text, PK | Clerk user id |
| `full_name` | text, not null | Display name |
| `email` | text, not null, unique | Copied from Clerk |
| `updated_at` | timestamptz | |

The row is created on first sign-in (see decision D1 in section 10).

### `family_spaces`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `name` | text, not null | Example: "El Amrani Family" |
| `created_by_user_id` | text, FK -> users | |
| `updated_at` | timestamptz | |

### `family_memberships`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid, FK -> family_spaces | |
| `user_id` | text, FK -> users | |
| `role` | `member_role` | `admin`, `caregiver`, `care_recipient` |
| `status` | `member_status` | `active`, `suspended`, `removed` |
| `joined_at` | timestamptz | |

Constraints: `unique (family_space_id, user_id)`, `unique (family_space_id, id)`.
Rule: every space must keep at least one active `admin`.

### `care_recipients`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid, FK -> family_spaces | |
| `full_name` | text, not null | |
| `date_of_birth` | date, nullable | |
| `time_zone` | text, not null | IANA name, default `Africa/Casablanca` (to confirm) |
| `linked_user_id` | text, FK -> users, nullable | Set if they have their own account (Dad's view) |
| `updated_at` | timestamptz | |

Constraint: `unique (family_space_id, id)`.

### `care_recipient_relationships`
Stores the relationship chosen in setup ("Dad", "Mom", "Parent", "Partner", "Other loved one"). It differs per family member.

| Column | Type | Notes |
|---|---|---|
| `family_space_id` | uuid | Part of both composite FKs |
| `membership_id` | uuid | FK (space, membership) -> family_memberships |
| `care_recipient_id` | uuid | FK (space, recipient) -> care_recipients |
| `relationship_label` | text, not null | |

Primary key: `(membership_id, care_recipient_id)`.

## 4. Invitations and permissions

### `invitations`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid, FK -> family_spaces | |
| `email` | text, not null | Stored lowercase |
| `invited_by_membership_id` | uuid | FK (space, membership) -> family_memberships |
| `role` | `member_role` | Role the invitee will get |
| `token_hash` | text, not null | Hash only. Never store the raw token |
| `status` | `invitation_status` | `pending`, `accepted`, `expired`, `revoked` |
| `expires_at` | timestamptz, not null | |
| `accepted_at` | timestamptz, nullable | |

Constraint: only one `pending` invitation per `(family_space_id, email)` (partial unique index).
The app can never read `token_hash` (column privileges revoked).

**Flow:** admin adds email and role -> Edge Function creates the invitation with an expiring token and sends the email -> invitee signs in with Clerk -> Edge Function validates the token hash, expiry, and status -> creates the `family_memberships` row and marks the invitation `accepted`. The app never inserts memberships itself.

### `membership_permissions` (NOT in v1)
Create only when roles are not enough. v1 uses roles only. Columns: `membership_id`, `permission` (text, for example `health_records.read`), `allowed` (boolean).

## 5. Medications

### `medications`
Stores prescription details, not daily confirmations.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `care_recipient_id` | uuid | FK (space, recipient) -> care_recipients |
| `name` | text, not null | |
| `prescribed_dosage` | text, not null | Exactly as prescribed. The app never suggests doses |
| `instructions` | text, nullable | From the prescription |
| `start_date` / `end_date` | date, nullable | |
| `photo_file_id` | uuid, nullable | FK (space, file) -> files |
| `status` | `medication_status` | `active`, `paused`, `ended` |
| `created_by_membership_id` | uuid | FK (space, membership) |
| `updated_at` | timestamptz | |

Constraint: `unique (family_space_id, id)`.

### `medication_schedules`
One medication can have several scheduled times.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `medication_id` | uuid | FK (space, medication) |
| `local_time` | time, not null | Example `08:00`, in the recipient's time zone |
| `recurrence_type` | `recurrence_type` | `daily` or `weekdays` |
| `weekdays` | smallint[], nullable | 1 = Monday ... 7 = Sunday, required if `weekdays` |
| `start_date` | date, not null | |
| `end_date` | date, nullable | |
| `active` | boolean, default true | |

Constraint: `unique (family_space_id, id)`.
When a prescription changes, set the old schedule `active = false` and create a new one. Do not edit history.

### `medication_caregivers`

| Column | Type | Notes |
|---|---|---|
| `family_space_id` | uuid | |
| `medication_id` | uuid | FK (space, medication) |
| `membership_id` | uuid | FK (space, membership) |
| `assigned_at` | timestamptz | |

Primary key: `(medication_id, membership_id)`.

### `dose_occurrences`
One specific scheduled dose on one specific date. **Each occurrence is independent.**

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `medication_id` | uuid | FK (space, medication) |
| `schedule_id` | uuid | FK (space, schedule) |
| `scheduled_at` | timestamptz, not null | Actual instant |
| `scheduled_local_date` | date, not null | Date in the recipient's time zone |
| `status` | `dose_status` | `pending`, `taken`, `unconfirmed` |
| `confirmed_by_user_id` | text, FK -> users, nullable | |
| `confirmed_at` | timestamptz, nullable | |

Constraints:
- `unique (schedule_id, scheduled_at)` so a dose is never generated twice.
- `check ((status = 'taken') = (confirmed_by_user_id is not null and confirmed_at is not null))`.
- A dose is confirmed once. A `taken` dose cannot be confirmed again.

Rules:
- A missing confirmation is **never** treated as taken. A background job moves old `pending` doses to `unconfirmed`.
- Occurrences are generated ahead of time (for example 7 days) by a scheduled job (Edge Function with pg_cron), using the recipient's time zone and handling daylight-saving changes.
- Confirmation happens **only** through the `confirm_dose(occurrence_id)` function (section 6). The client cannot update this table directly.

## 6. Tasks and appointments

### `tasks`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `care_recipient_id` | uuid | FK (space, recipient) |
| `title` | text, not null | |
| `description` | text, nullable | |
| `assigned_to_membership_id` | uuid, nullable | FK (space, membership) |
| `appointment_id` | uuid, nullable | FK (space, appointment) |
| `due_at` | timestamptz, nullable | |
| `status` | `task_status` | `open`, `done`, `cancelled` |
| `completed_by_membership_id` | uuid, nullable | FK (space, membership) |
| `completed_at` | timestamptz, nullable | |
| `created_by_membership_id` | uuid | FK (space, membership) |
| `updated_at` | timestamptz | |

Reopening a task clears `completed_by_membership_id` and `completed_at`. Multiple assignees would need a `task_assignees` table later (not v1).

### `appointments`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `care_recipient_id` | uuid | FK (space, recipient) |
| `title` | text, not null | |
| `clinician_name` | text, nullable | |
| `starts_at` | timestamptz, not null | |
| `time_zone` | text, not null | |
| `location` | text, nullable | |
| `notes` | text, nullable | |
| `status` | `appointment_status` | `scheduled`, `completed`, `cancelled` |
| `completed_at` | timestamptz, nullable | |
| `completed_by_membership_id` | uuid, nullable | FK (space, membership) |
| `created_by_membership_id` | uuid | FK (space, membership) |
| `updated_at` | timestamptz | |

A past date does not mean the visit happened. `completed` is always an explicit action. Constraint: `unique (family_space_id, id)`.

### `appointment_caregivers`

| Column | Type | Notes |
|---|---|---|
| `family_space_id` | uuid | |
| `appointment_id` | uuid | FK (space, appointment) |
| `membership_id` | uuid | FK (space, membership) |
| `role` | text, nullable | Example `attending`, `backup` |

Primary key: `(appointment_id, membership_id)`.

## 7. Health records, files, notifications, audit

### `health_records`
A record can hold notes, files, or both. One record, linked from both Appointments and Health records (never copied).

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `care_recipient_id` | uuid | FK (space, recipient) |
| `appointment_id` | uuid, nullable | FK (space, appointment) |
| `title` | text, not null | |
| `category` | `record_category` | `prescription`, `doctor_note`, `medical_history`, `other` |
| `record_date` | date, nullable | |
| `notes` | text, nullable | |
| `created_by_membership_id` | uuid | FK (space, membership) |
| `updated_at` | timestamptz | |

Constraint: `unique (family_space_id, id)`.

### `files`
Metadata only. The file itself lives in private Supabase Storage.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `storage_key` | text, not null, unique | Path in the bucket |
| `original_name` | text, not null | |
| `content_type` | text, not null | Allowed: `application/pdf`, `image/jpeg`, `image/png` |
| `size_bytes` | integer, not null | Max size to confirm (for example 10 MB) |
| `uploaded_by_membership_id` | uuid | FK (space, membership) |

Constraint: `unique (family_space_id, id)`.

### `health_record_files`

| Column | Type | Notes |
|---|---|---|
| `family_space_id` | uuid | |
| `health_record_id` | uuid | FK (space, record) |
| `file_id` | uuid | FK (space, file) |

Primary key: `(health_record_id, file_id)`.

**Storage:** one private bucket `care-files`. Object path: `{family_space_id}/{file_id}`. Storage policies check that the first folder is a space the user belongs to. Files are opened with short-lived signed URLs.

**Document flow:** appointment marked completed -> upload file to storage -> create `health_records` row linked to the appointment -> insert `files` row -> link in `health_record_files`.

### `notifications`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `user_id` | text, FK -> users | Recipient |
| `type` | `notification_type` | `medication`, `task`, `appointment`, `invitation` |
| `title`, `message` | text, not null | Keep medical details out of the text |
| `related_type` | text, nullable | Example `dose_occurrence` |
| `related_id` | uuid, nullable | |
| `read_at` | timestamptz, nullable | |

Notifications are created by server-side code only. Push delivery needs a scheduler or job (not just tables).

### `notification_preferences`

| Column | Type | Notes |
|---|---|---|
| `user_id` | text, FK -> users | |
| `notification_type` | `notification_type` | |
| `channel` | `notification_channel` | `in_app`, `email`, `push` |
| `enabled` | boolean, not null | |

Primary key: `(user_id, notification_type, channel)`.

### `audit_events`
Append-only. No updates, no deletes.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid, PK | |
| `family_space_id` | uuid | |
| `actor_user_id` | text, FK -> users, nullable | |
| `action` | text, not null | `member.invited`, `medication.created`, `dose.confirmed`, `task.completed`, `appointment.completed`, `health_record.created`, `health_record.accessed` |
| `entity_type` | text, not null | |
| `entity_id` | uuid, not null | |

Written by database triggers or server functions. Never store medical details in it.

## 8. Enum types

```text
member_role:           admin | caregiver | care_recipient
member_status:         active | suspended | removed
invitation_status:     pending | accepted | expired | revoked
medication_status:     active | paused | ended
recurrence_type:       daily | weekdays
dose_status:           pending | taken | unconfirmed
task_status:           open | done | cancelled
appointment_status:    scheduled | completed | cancelled
record_category:       prescription | doctor_note | medical_history | other
notification_type:     medication | task | appointment | invitation
notification_channel:  in_app | email | push
```

## 9. Security rules (RLS) in plain words

Roles in v1: **admin** (the family organizer), **caregiver**, **care_recipient** (Dad's view).

| Table | Read | Write |
|---|---|---|
| `users` | Own row, plus users who share a family space (name only) | Own row only |
| `family_spaces` | Members | Admin updates. Creation only through `create_family_space()` |
| `family_memberships` | Members of the space | Admin only. Joining only through the invitation Edge Function |
| `care_recipients`, `care_recipient_relationships` | Members | Admin |
| `invitations` | Admin (never `token_hash`) | Admin creates and revokes. Accepting only through the Edge Function |
| `medications`, `medication_schedules`, `medication_caregivers` | Members | Admin and caregiver |
| `dose_occurrences` | Members | **No direct writes.** `confirm_dose()` only |
| `tasks` | Admin and caregiver | Admin and caregiver |
| `appointments`, `appointment_caregivers` | Members | Admin and caregiver |
| `health_records`, `health_record_files`, `files` | Admin, caregiver, and the linked care recipient | Admin and caregiver |
| `notifications` | Own rows | Own rows: only `read_at`. Inserts by server only |
| `notification_preferences` | Own rows | Own rows |
| `audit_events` | Admin | Server and triggers only. Never update or delete |

"Members" means a user with an **active** membership in that family space.

### Helper functions (security definer, `set search_path = ''`)

```sql
-- true if the signed-in Clerk user is an active member of the space
create function public.is_space_member(space uuid) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.family_memberships m
    where m.family_space_id = space
      and m.user_id = (select auth.jwt()->>'sub')
      and m.status = 'active'
  );
$$;

-- returns the signed-in user's role in the space, or null
create function public.space_role(space uuid) returns public.member_role
language sql stable security definer set search_path = '' as $$
  select m.role from public.family_memberships m
  where m.family_space_id = space
    and m.user_id = (select auth.jwt()->>'sub')
    and m.status = 'active';
$$;
```

### Policy pattern (example)

```sql
alter table public.tasks enable row level security;

create policy tasks_select on public.tasks for select to authenticated
  using (public.space_role(family_space_id) in ('admin', 'caregiver'));

create policy tasks_write on public.tasks for all to authenticated
  using (public.space_role(family_space_id) in ('admin', 'caregiver'))
  with check (public.space_role(family_space_id) in ('admin', 'caregiver'));
```

### Server functions (RPC / Edge Functions)

| Function | What it does |
|---|---|
| `create_family_space(space_name, recipient_name, relationship_label)` | In one transaction: creates the user profile if missing, the space, the admin membership, the care recipient, and the relationship |
| `confirm_dose(occurrence_id)` | Checks the caller may confirm it (assigned caregiver, admin, or the linked care recipient). Allowed only if status is `pending`. Sets `taken`, `confirmed_by_user_id` from the token, `confirmed_at = now()` on the server. Writes an audit event |
| `accept_invitation(token)` (Edge Function) | Validates token hash, expiry, status. Creates the membership. Marks the invitation `accepted` |
| `generate_dose_occurrences()` (scheduled job) | Creates upcoming occurrences from active schedules in the recipient's time zone |
| `mark_missed_doses()` (scheduled job) | Moves old `pending` doses to `unconfirmed` |

### Required tests (`supabase/tests/`)
- A user outside a space cannot read or write any row of that space, on every table.
- A caregiver cannot manage members or invitations.
- A care recipient cannot read tasks or edit medications.
- A dose cannot be confirmed twice, and cannot be confirmed by an unrelated user.
- A record cannot be linked to a record from another family space.
- A user cannot read `token_hash`.

## 10. Decisions and open questions

- **D1: profile creation.** Default: the app creates the `users` row on first sign-in through `create_family_space()` or an upsert limited to the caller's own id. Alternative: a Clerk webhook to an Edge Function. Confirm.
- **D2: differences from the diagram.** The diagram shows a subset of columns. This file adds `family_space_id` to child tables (`medication_schedules`, `medication_caregivers`, `dose_occurrences`, `appointment_caregivers`, `health_record_files`) for same-space integrity and faster RLS. `recurrence` is structured (`recurrence_type` + `weekdays`) instead of one string. `notification_preferences` has a composite primary key.
- **D3: `membership_permissions`** is postponed (not in v1).
- **Q1:** may a care recipient see health records? Default above says yes (read only). Confirm with the consent model.
- **Q2:** maximum file size and retention period for documents and history.
- **Q3:** what happens to a space when its last admin leaves or deletes their account?
- **Q4:** push delivery provider and how reminders are triggered.

## 11. Security requirements before real data

- Server-side authorization on every request (RLS plus functions), never only in the UI.
- Private storage, upload validation (type and size), signed URLs.
- Encryption in transit and at rest, backups, retention and deletion policy.
- Audit logging for sensitive actions.
- A consent and access model for the care recipient.
- Security and legal review for the countries where the app will operate.
- Fictional development data (seed.sql) must never be mixed with real medical information, and seed data is for local use only.
