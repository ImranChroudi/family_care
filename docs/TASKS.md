# FamilyCare - Build Tasks

> The build order for v1. One task = one AI session. Read `AGENTS.md` and `docs/SPEC.md` first, then only the docs the task names.
> Update the **Status** column after each task is merged. Never start a task before the ones it depends on are done.

**Status values:** `todo` | `doing` | `done` | `blocked` | `skipped`

> This is a **greenfield** project: there is no prototype and no existing app code. The repo only has the default Flutter template.

## How to use this file

1. Pick the first task with status `todo` whose dependencies are `done`.
2. Open a **fresh** OpenCode session. Start in **Plan** mode.
3. Paste the task's prompt. Read the plan. Fix anything wrong. Then say "implement" (Build mode).
4. Run `dart format .`, `flutter analyze`, `flutter test`. For database tasks also run `npx supabase db reset` and `npx supabase test db`.
5. Read the whole diff yourself. Commit on a feature branch. Update the status here.
6. Start a new session for the next task.

If the AI makes the same mistake twice, add a rule to `AGENTS.md` instead of repeating the correction.

## Environment reminder (all tasks)

- Supabase runs **locally** (`npx supabase start`, Docker running). No hosted project, no `link`, no `db push`.
- Clerk **development** instance only. Fake data only.
- Schema changes only through migrations in `supabase/migrations/`.
- Android emulator reaches the Mac at `10.0.2.2`, not `127.0.0.1`.
- No new package without asking. Packages needed are listed in Task 2.

## Definition of done (every task)

- [ ] Works as described in the spec and database doc
- [ ] `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` pass
- [ ] DB tasks: migration added, `db reset` works, policy tests pass
- [ ] Screens: loading, empty, error, success states; RTL checked; strings localized
- [ ] No hardcoded colors, strings, secrets
- [ ] Nothing from "Not in v1" was added
- [ ] Diff reviewed by me, committed, status updated here

## Overview

| # | Task | Depends on | Status |
|---|---|---|---|
| 0 | Project preparation | none | done |
| 1 | ~~Analyze the existing prototype~~ (not needed: greenfield) | 0 | skipped |
| 2 | App foundation (theme, router, shell, l10n) | 0 | todo |
| 3 | Core database: spaces, members, recipients + security | 0 | todo |
| 4 | Clerk sign in and sign up | 2, 3 | todo |
| 5 | Create care space and care-recipient setup | 4 | todo |
| 6 | Invite family | 5 | todo |
| 7 | Medications database + dose confirmation | 3 | todo |
| 8 | Medications screens | 5, 7 | todo |
| 9 | Dose generation jobs | 7 | todo |
| 10 | Family tasks | 5 | todo |
| 11 | Appointments | 5 | todo |
| 12 | Documents and health records | 11 | todo |
| 13 | Home overview | 8, 10, 11 | todo |
| 14 | Dad's view | 8 | todo |
| 15 | In-app notifications | 8, 10, 11 | todo |
| 16 | Push reminders | 9, 15 | todo |
| 17 | Profile and care profile | 5 | todo |
| 18 | Hardening before real data | all | todo |

---

## Task 0: Project preparation

**Goal:** the repo is ready for AI-assisted work.
**Read:** `AGENTS.md`, `docs/SPEC.md`.
**Do (mostly manual, small):**
- Files exist: `AGENTS.md`, `docs/SPEC.md`, `docs/DATABASE.md`, `docs/UI_GUIDE.md`, `docs/TASKS.md`
- `.gitignore` includes `.env`, `supabase/.temp/`, `supabase/.branches/`, `node_modules/`
- `.env.example` lists variable names with fake values (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`, `CLERK_PUBLISHABLE_KEY`)
- `analysis_options.yaml` uses strict lints (ask before adding `very_good_analysis`)
- Git initialized, first commit made, work happens on feature branches
- `npx supabase start` works and Studio opens at `http://127.0.0.1:54323`

**Done when:** `git status` is clean and Supabase starts.

```
Read AGENTS.md and everything in docs/. Summarize in 10 lines: what the app is,
the stack, the environment (local Supabase), and the 5 most important rules.
Then list anything in the repo that contradicts the docs. Do not change files.
```

---

## Task 1: SKIPPED (greenfield project)

**Not needed:** there is no prototype and no existing app code. Go straight to Task 2.
The prompt below is kept only in case you inherit code later. Do not run it now.
**Depends on:** 0.

```
Analyze the existing Flutter code in lib/. Do NOT change anything.
Report:
1. Current folder structure, state management, navigation, and packages in pubspec.yaml.
2. Differences from AGENTS.md (Riverpod, go_router, feature-first, freezed).
3. What can be reused: screens, widgets, theme, fictional data.
4. Where fictional El Amrani data lives and how to isolate it into a demo mode.
5. A migration plan in small, safe steps, ordered, each step independently testable.
Save the plan to docs/MIGRATION_PLAN.md.
```

**Done when:** `docs/MIGRATION_PLAN.md` exists and I agree with it.

---

## Task 2: App foundation

**Goal:** a clean base with no features and no backend.
**Read:** `AGENTS.md`, `docs/UI_GUIDE.md`.
**Touch:** `lib/core/`, `lib/main.dart`, `pubspec.yaml`, `l10n` files, tests.

**Packages to approve (add only these):** `flutter_riverpod`, `go_router`, `freezed_annotation` + `freezed` + `json_serializable` + `build_runner` (dev), `intl`, `flutter_localizations`, `mocktail` (dev), `supabase_flutter`.

```
Goal: build the app foundation.
Context: AGENTS.md, docs/UI_GUIDE.md. This is greenfield: lib/ only contains the default Flutter template.
Do:
- Theme (light) from the UI guide tokens as ThemeData + ThemeExtension (status colors, spacing).
- go_router with a shell route and the five destinations as empty placeholder pages.
- AppShell: bottom navigation under 900 dp, sidebar from 900 dp (plus Health records).
- Localization (ARB) with English and Arabic, RTL working.
- Shared widgets: loading skeleton, empty state, error state with retry, status chip.
- Config class reading SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, CLERK_PUBLISHABLE_KEY from --dart-define.
- Replace the default counter app and the default test with the real foundation and real tests.
- The template uses the material_ui package: import `package:material_ui/material_ui.dart` everywhere and migrate old imports with `dart fix --apply --code=migrate_design_widgets`.
Constraints: only the packages I approved; touch only lib/core, lib/main.dart, pubspec.yaml, l10n, test.
Done when: analyze + tests pass, app runs on a simulator, nav works on narrow and wide windows in English and Arabic.
First give me a plan. Do not code yet.
```

---

## Task 3: Core database and security

**Goal:** users, spaces, memberships, recipients, and their security rules, tested.
**Read:** `AGENTS.md` (section 3.1), `docs/DATABASE.md`.
**Touch:** `supabase/` only (migrations, tests, seed).

```
Goal: create the first migration for the core tables.
Context: docs/DATABASE.md (sections 1, 3, 8, 9), AGENTS.md section 3.1.
Do:
- Enum types, tables: users (text id), family_spaces, family_memberships,
  care_recipients, care_recipient_relationships, with composite same-space keys and updated_at triggers.
- Helper functions is_space_member and space_role (security definer, search_path empty).
- RLS enabled on every table, policies exactly as the access table says.
- create_family_space(space_name, recipient_name, relationship_label) RPC, one transaction.
- seed.sql with fictional data only.
- pgTAP tests in supabase/tests/ that simulate Clerk tokens by setting request.jwt.claims
  (sub = a text Clerk-style id, role = authenticated). Cover: outsider cannot read or write,
  caregiver cannot manage members, last admin rule, cross-space linking fails.
Constraints: no Flutter code. Migration file only, via `npx supabase migration new`.
Done when: `npx supabase db reset` and `npx supabase test db` pass.
First give me a plan. Do not code yet.
```

---

## Task 4: Clerk sign in and sign up

**Goal:** real authentication, with Supabase accepting the Clerk token locally.
**Read:** `AGENTS.md` (3.1), `docs/UI_GUIDE.md` (screens), current Clerk and Supabase docs.
**Risk:** `clerk_flutter` is beta. Pin the exact version.

```
Goal: Clerk authentication connected to local Supabase.
Context: AGENTS.md section 3.1, docs/UI_GUIDE.md.
First, using the official Clerk and Supabase docs, find out:
(a) how the Clerk Flutter SDK is set up and how to get the session token,
(b) how to configure Clerk as a third-party auth provider in the LOCAL Supabase CLI config (config.jsonc).
Do not guess the config format. Show me what you found with links, then give a plan.
Do (after I approve):
- AuthRepository interface in domain; Clerk implementation in data; Riverpod auth state.
- Supabase.initialize with the accessToken callback returning the Clerk session token.
- Sign in and sign up screens following the UI guide; route guards in go_router (signed out -> sign in).
- Sign out.
Constraints: pin clerk_flutter exactly; no direct clerk_flutter imports outside the data layer; never call supabase.auth.*.
Done when: I can sign up and sign in with a Clerk dev user, and an authenticated query to local Supabase succeeds
(proves auth.jwt()->>'sub' is the Clerk id). Unit tests use a fake AuthRepository.
First give me the research and a plan. Do not code yet.
```

---

## Task 5: Create care space and care-recipient setup

**Depends on:** 4. **Read:** `docs/SPEC.md` (features 1, 2), `docs/DATABASE.md`.

```
Goal: after sign up, the user sets up the care recipient and the space is created.
Context: spec features 1-2, DATABASE.md section 9 (create_family_space).
Do:
- Care-recipient setup screen: name + relationship chips (Dad, Mom, Parent, Partner, Other with text field).
- Call create_family_space through a repository (data layer). Handle loading, error, double-submit.
- After success go to the next onboarding step (Task 6 placeholder), then Home.
- On sign in, if the user has no space, send them to setup; otherwise to Home.
- Home shows the recipient's real name and relationship in the care profile card.
Constraints: touch features/auth, features/care_space, core router only.
Done when: widget + unit tests pass; manually: new user -> setup -> Home shows their data; rows exist in local Studio.
First give me a plan. Do not code yet.
```

---

## Task 6: Invite family

**Depends on:** 5. **Read:** `docs/DATABASE.md` (invitations, section 4 flow).

```
Goal: invite family members by email and let them join.
Context: DATABASE.md invitations table and flow, SPEC feature 3.
Do:
- Migration: invitations table, RLS (admin only, token_hash never readable), partial unique index for one pending invite per email.
- Edge Function create_invitation: admin only, creates a random token, stores only its hash, sends the email.
  Locally the email must appear in Mailpit (http://127.0.0.1:54324).
- Edge Function accept_invitation: validates hash, expiry, status; creates the membership; marks accepted.
- Flutter: invite step (add email, list with remove, skip), "Invite family" in the Family page, accept flow for an invited user after Clerk sign in.
- Tests: expired/revoked/wrong-token/wrong-email cases fail; cannot join another space.
Constraints: email sending only from the Edge Function; the app never inserts memberships.
Done when: I invite a second Clerk test user, see the email in Mailpit, accept it, and both see the same space.
First give me a plan. Do not code yet.
```

---

## Task 7: Medications database and dose confirmation

**Read:** `docs/DATABASE.md` (sections 5, 9). **Touch:** `supabase/` only.

```
Goal: medications, schedules, caregivers, dose occurrences, and safe confirmation.
Context: DATABASE.md sections 5 and 9.
Do:
- Migration: medications, medication_schedules, medication_caregivers, dose_occurrences with all constraints
  (unique schedule_id+scheduled_at, taken-requires-confirmer check, composite same-space keys).
- RLS exactly as the access table: no direct writes to dose_occurrences.
- confirm_dose(occurrence_id): only pending doses, only assigned caregiver / admin / linked care recipient,
  confirmed_by from the token, confirmed_at = now() on the server, writes an audit event.
- audit_events table + trigger/function (append-only).
- Tests: double confirm fails, unrelated user fails, outsider cannot read, cross-space link fails.
Constraints: no Flutter code; fictional seed data only.
Done when: db reset and test db pass.
First give me a plan. Do not code yet.
```

---

## Task 8: Medications screens

**Depends on:** 5, 7. **Read:** `docs/UI_GUIDE.md` (sections 4, 5, 8), spec feature 5.

```
Goal: medications UI connected to the database.
Context: spec feature 5, UI_GUIDE sections 4, 5, 8, DATABASE.md section 5.
Do:
- Medications page with Today / History tabs, doses grouped by time, status chips (icon+text+color).
- Add / edit medication: prescription details, multiple times, caregivers, optional photo (upload deferred to Task 12 storage rules: leave the field disabled or stubbed).
- Medication details view.
- Confirm one dose through confirm_dose; show who and when; prevent double taps; handle failure honestly.
- Show the "enter exactly as prescribed" note. Never suggest doses.
Constraints: feature-first folders, Riverpod, repositories in data layer.
Done when: tests cover confirm flow and states; manually confirm a seeded dose and see it in History.
First give me a plan. Do not code yet.
```

---

## Task 9: Dose generation jobs

**Depends on:** 7. **Risk:** time zones and daylight saving.

```
Goal: automatically create and expire dose occurrences.
Context: DATABASE.md section 5 (dose_occurrences rules).
Do:
- generate_dose_occurrences(): for active schedules, create occurrences for the next 7 days in the recipient's time_zone, idempotent.
- mark_missed_doses(): pending doses older than a defined grace period become 'unconfirmed' (propose the grace period, I approve).
- Schedule them (pg_cron or an Edge Function with a schedule) and document how to run them manually locally.
- Tests: daily and weekday recurrence, schedule end dates, daylight-saving change, running twice creates no duplicates.
Constraints: unconfirmed is never treated as taken.
Done when: tests pass and I can run both jobs manually against local Supabase.
First give me a plan. Do not code yet.
```

---

## Task 10: Family tasks

**Read:** spec feature 6, `docs/DATABASE.md` section 6.

```
Goal: shared family tasks, database and UI together.
Do:
- Migration: tasks table + RLS (admin and caregiver) + tests.
- Family page: member cards, task list with checkboxes (48x48 target), add task (title, assignee, due option), mark done / reopen.
- Reopening clears completed_by and completed_at.
Constraints: no "My tasks" filter (not in v1).
Done when: tests pass; two test users see the same task list.
First give me a plan. Do not code yet.
```

---

## Task 11: Appointments

**Read:** spec feature 7, `docs/DATABASE.md` section 6.

```
Goal: appointments, database and UI.
Do:
- Migration: appointments, appointment_caregivers + RLS + tests.
- Appointments page: Upcoming / Past visits tabs, add appointment, details view, "Mark appointment done" (explicit completed status).
- Store the appointment time zone; display times correctly.
Done when: tests pass; a past date is NOT shown as completed unless marked done.
First give me a plan. Do not code yet.
```

---

## Task 12: Documents and health records

**Depends on:** 11. **Read:** `docs/DATABASE.md` section 7, spec feature 8.

```
Goal: attach documents to completed appointments and list them under Health records.
Do:
- Migration: health_records, files, health_record_files + RLS; private storage bucket care-files
  (path {family_space_id}/{file_id}) with storage policies; allowed types PDF/JPEG/PNG and a size limit I approve.
- Upload after "Mark done"; view (signed URL, short expiry), download, remove (with confirmation).
- Health records page: list of records linked to appointments (categories with direct uploads are NOT in v1).
- Enable the medication photo upload using the same storage rules.
- Tests: another space cannot read files; wrong type/size rejected.
Done when: tests pass; uploaded file opens only through a signed URL.
First give me a plan. Do not code yet.
```

---

## Task 13: Home overview

**Depends on:** 8, 10, 11.

```
Goal: Home page with real data.
Context: spec feature 4, UI_GUIDE screen guidance for Home.
Do: care-recipient card; medication confirmation summary; task completion summary; next appointment;
"needs attention" medication (only if present); today's medications; family responsibilities; recent activity (from audit_events); quick actions.
Constraints: reuse existing repositories and providers; no new tables. Use Riverpod select to avoid rebuilds.
Done when: all four states handled; values match the data in Studio.
First give me a plan. Do not code yet.
```

---

## Task 14: Dad's view

**Depends on:** 8. **Read:** `docs/UI_GUIDE.md` section 7.

```
Goal: simplified screen for the care recipient.
Do:
- Route for a user whose role is care_recipient (and a preview from the top bar for caregivers).
- Large medication cards (photo, name, dosage, time), "I took this" -> dialog "Yes, I took it" / "Not yet"; only "Yes" calls confirm_dose.
- Upcoming appointments, read-only. No navigation bar. Text 20 sp or more, buttons 64 dp or more.
Done when: widget tests for the dialog flow; a doubly-tapped confirm only confirms once.
First give me a plan. Do not code yet.
```

---

## Task 15: In-app notifications

**Read:** `docs/DATABASE.md` section 7 (notifications).

```
Goal: in-app notifications list.
Do:
- Migration: notifications, notification_preferences + RLS (own rows) + tests. Inserts by server code only.
- Database triggers or functions create notifications for: dose pending/needs attention, task assigned, appointment upcoming.
- Notifications page: filters All / Medication / Appointments / Tasks, unread dot, mark as read, bell with unread count.
- Notification text must be generic: no drug names or medical details.
Done when: tests pass; assigning a task creates a notification for the assignee only.
First give me a plan. Do not code yet.
```

---

## Task 16: Push reminders

**Blocked until a decision is made** on the push provider (open question in the spec).

```
Goal: push reminders for upcoming doses and appointments.
First: propose options (for example FCM for delivery only, triggered from Supabase), with trade-offs for Android and iOS,
and what must be configured. Do not code. I will choose.
Then (after my choice): device token table + RLS, Edge Function to send, scheduling, user preferences, generic text only, tests.
Open questions to settle first: who is reminded when several caregivers are assigned to one medication.
```

---

## Task 17: Profile and care profile

```
Goal: Profile and Care profile pages with real data.
Do: user card, care-recipient card, family members list (read-only role display; permission editing is NOT in v1),
link to Health records, notification preferences (connected to Task 15), language setting, sign out, "preview Dad's view".
Constraints: no granular permissions screen.
Done when: tests pass and preferences persist.
First give me a plan. Do not code yet.
```

---

## Task 18: Hardening before real data

**Do not enter real medical data until this is done.**

```
Goal: security and quality review.
Do a review and report (do not fix silently):
1. Every table and storage bucket has RLS/policies; list any gap.
2. No secret key or production key in the repo or app; check git history for leaks.
3. All policy tests pass; add missing tests (outsider, role limits, cross-space, token_hash).
4. Make sure no seed or fictional data can reach a hosted project; seed.sql is for local use only.
5. Logging: no health data, emails, or tokens in logs or analytics.
6. Performance review in profile mode with DevTools: rebuilds, list builders, image sizes, disposals.
7. Accessibility, RTL, and text scale pass on every screen against the UI guide checklist.
8. List what is needed before production: hosted Supabase project, Clerk production instance, backups,
   retention policy, privacy policy, consent model, legal review for the target countries.
Give me a prioritized list of findings with file references.
```

---

## Decisions log (fill in as you go)

| Date | Decision | Why |
|---|---|---|
| | Local Supabase through CLI + Docker for development | No hosted project needed yet; safe for fake data |
| | Clerk for auth, Supabase Auth not used | Chosen auth provider |
| | | |
