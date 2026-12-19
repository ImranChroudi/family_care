# FamilyCare - Product Spec v1

> Status: greenfield. No prototype and no app code exist yet. The pages and flows described in this spec are the design target for v1.
> v1 is a working app with real accounts, real data, and real reminders.
> **Current development phase: everything runs against a LOCAL Supabase** (Supabase CLI + Docker on the developer's Mac). No hosted Supabase project exists yet. See "Environments" below.

## Problem
Families who care for an elderly parent or loved one share the work informally through calls and messages. Medication doses get missed or confirmed twice, appointments are forgotten, tasks are unclear, and documents from doctor visits get lost. Existing health apps are built for the patient alone, are too complex, and give the family no shared view.

## Solution
A shared care space where a family tracks medications, tasks, appointments, and visit documents in one place, with a simple view for the person receiving care.

## Target users
- **Primary:** the family caregiver (adult child, partner), who manages care and invites others. Comfortable with a smartphone.
- **Secondary:** other family members who share tasks and appointments.
- **Care recipient:** an older adult with low tech confidence who only needs to see and confirm their medications ("Dad's view").

## Core features (v1)
1. **Sign up / sign in:** a user creates an account with name, email, and password, and signs in later.
2. **Care-recipient setup:** after sign-up, the user enters the recipient's name and relationship (Dad, Mom, Parent, Partner, Other); this creates the care space.
3. **Invite family:** the admin adds one or more emails, removes any before sending, or skips; invited people receive an email and join the same care space.
4. **Home overview:** shows the care profile, today's medication confirmation summary, task completion summary, next appointment, medications needing attention, and recent activity.
5. **Medications:** users add a medication (name, dosage, instructions, optional photo, one or more daily times, responsible caregivers), edit it, and confirm each scheduled dose separately; a History tab shows past doses.
6. **Family tasks:** users add a task with a title, assignee, and due option, and mark it done or reopen it; all members see the same list.
7. **Appointments:** users add visits (name, doctor, date, time, location, accompanying caregiver), view Upcoming and Past tabs, and mark a visit done.
8. **Appointment documents and health records:** after a visit is done, users attach a PDF or image, then view, download, or remove it; documents are also listed under Health records.
9. **Notifications:** an in-app list filtered by All, Medication, Appointments, and Tasks, plus push reminders for upcoming doses and appointments.
10. **Dad's view:** a simplified screen with large medication cards, a reminder, a confirm dialog ("I took this"), and upcoming appointments.

## Not in v1
- Real-time chat between family members
- Granular permission roles beyond admin and member
- Doctor/pharmacy integrations and prescription refills
- Health-record categories with direct uploads (prescriptions, notes, history)
- "My tasks" filter and weekly overview analytics
- Multiple care recipients per account
- Payments or a premium plan
- Wearables and vitals tracking
- Languages beyond the launch language(s) (to confirm)

## Screens and navigation
- **Auth flow:** Sign in -> Home. Sign up -> Care-recipient setup -> Invite family -> Home.
- **Bottom navigation (mobile):** Home, Medications, Family, Appointments, Profile. Desktop uses a sidebar with the same pages plus Health records.
- **Other views:** Notifications (top-bar bell), Care profile, Dad's view, Appointment details, Medication details.

## Platforms and tech
- **Platforms:** Flutter, Android and iOS, responsive layout for larger screens (to confirm)
- **Auth:** Clerk (email and password in v1, Google sign-in later). Supabase receives Clerk's session token; Supabase Auth is not used.
- **Backend:** Supabase: Postgres database with Row Level Security, private file storage, Edge Functions (invitation emails, reminders). **For now it runs locally** through the Supabase CLI and Docker (see "Environments").
- **Push notifications:** to confirm (for example Firebase Cloud Messaging only for delivery, triggered from Supabase)
- **Languages:** to confirm (e.g. Arabic, French, English)
- **Privacy:** health data is sensitive; encrypt in transit and at rest, restrict access to members of the same care space only

## Environments

| Environment | Status | Backend | Data |
|---|---|---|---|
| **Local** | **In use now** | Supabase CLI + Docker on the developer's Mac | Fake data only |
| Hosted dev/staging | Not created yet | A separate hosted Supabase project (later) | Fake data only |
| Production | Not created yet | Its own hosted Supabase project (later) | Real data, only after the security review |

### Local development setup (current)
- The Supabase CLI is run with `npx supabase ...` (the global `supabase` command is not installed). The project folder `supabase/` already exists (created with `npx supabase init`) and contains `config.jsonc`.
- Docker must be running before `npx supabase start`. Stop with `npx supabase stop` (this keeps the local data). Never use `--no-backup` or `db reset` without telling me.
- Local services (default ports):
  - API / Project URL: `http://127.0.0.1:54321`
  - Studio (dashboard): `http://127.0.0.1:54323`
  - Mailpit (test emails, including invitation emails): `http://127.0.0.1:54324`
  - Postgres: `postgresql://postgres:postgres@127.0.0.1:54322/postgres`
- **The Flutter app host depends on where it runs:** iOS simulator, web, and desktop use `127.0.0.1`. The **Android emulator uses `10.0.2.2`**. A real phone uses the Mac's local network IP.
- Config is passed to the app with `--dart-define` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, and the Clerk publishable key), never hardcoded. Only the **publishable** key is used in the app. The **secret** key is never put in the app or in Git. `.env.example` lists the variable names with fake values.
- **Schema changes only through migrations** in `supabase/migrations/` (`npx supabase migration new <name>`), including all RLS policies and database functions. Never create or change tables only through Studio. Test data goes in `supabase/seed.sql`. Policy tests go in `supabase/tests/`.
- Treat the local database as disposable: anything not in a migration or in `seed.sql` can be lost.
- Edge Functions (invitations, reminders) live in `supabase/functions/` and are tested locally. Invitation emails are caught by Mailpit, nothing is sent to real addresses.
- Scheduled jobs (dose generation, missed-dose check) must also work locally, or have a documented manual way to run them for testing.
- Clerk uses a **development** instance only. Connecting Clerk to the local Supabase (third-party auth) is configured in the Supabase CLI config. Check the current CLI configuration docs before changing it, and do not guess the format.

### Rules for this phase
- Do **not** run `supabase login`, `supabase link`, `supabase db push`, or any command that touches a hosted project without my explicit approval.
- Do **not** create or use a hosted Supabase project, and do not use production keys, in this phase.
- Use fictional data only. Real medical information is never entered locally or anywhere else until the security review is done.
- Code must read the Supabase URL and keys from configuration, so moving to a hosted project later only changes configuration, not code.

## Rules the app must follow
- Medication details come from a healthcare professional's prescription; the app records them and never suggests doses.
- Each scheduled dose time is confirmed independently and the confirmation is stamped with who confirmed it and when.
- Only members of a care space can see its data.
- All development and test data is fictional (`supabase/seed.sql`, tests). Real medical information is never used before the security review.

## Success criteria
- A new caregiver can sign up, set up the care recipient, and add a first medication in under 3 minutes.
- An invited family member can join and see the same medications, tasks, and appointments.
- A dose reminder reaches the right caregiver at the scheduled time, and a confirmation appears for the whole family within a few seconds.
- A care recipient can confirm a dose in Dad's view in two taps.
- Data and attached documents are still there after the app is closed and reopened.

## Open questions
- When do we create the hosted dev/staging project, and who owns it?
- How exactly is Clerk configured as third-party auth in the local Supabase CLI config (config.jsonc)? Verify in the docs before implementing.
- How are push notifications and scheduled jobs tested locally?
- Which launch languages?
- How will push notifications be delivered (FCM/APNs) and triggered from Supabase?
- Clerk's Flutter SDK is in beta: is that acceptable for launch, and what is the fallback if it blocks us?
- How does an invited person join: by email link, or by signing up with the invited email?
- Who gets the reminder when several caregivers are assigned to one medication?
- How long is medication history kept?
- What happens to a care space if the admin leaves?
