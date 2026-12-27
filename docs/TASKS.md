# FamilyCare - Build Tasks (Firebase)

> The build order for v1. One task = one AI session. Read `AGENTS.md` and `docs/SPEC.md` first, then only the docs the task names.
> Update the **Status** column after each task is merged. Never start a task before the ones it depends on are done.
> The backend is **Firebase** (Auth, Firestore, Storage, Functions) running on the **Local Emulator Suite**. We moved here from Supabase and Clerk.

**Status values:** `todo` | `doing` | `done` | `blocked` | `skipped`

> Greenfield project: no prototype, no fictional app data. The repo contains the Flutter foundation (Task 2) and leftovers of the old Supabase attempt, which Task 3a removes.

## How to use this file

1. Pick the first task with status `todo` whose dependencies are `done`.
2. Open a **fresh** OpenCode session. Start in **Plan** mode.
3. Paste the task's prompt. Read the plan. Fix anything wrong. Then say "implement" (Build mode).
4. Run `dart format .`, `flutter analyze`, `flutter test`. For backend tasks also run the emulator tests for rules and functions.
5. Read the whole diff yourself. Commit on a feature branch. Update the status here.
6. Start a new session for the next task.

If the AI makes the same mistake twice, add a rule to `AGENTS.md` instead of repeating the correction.

## Screens reference

`docs/PAGES.md` is the source of truth for **which screens exist, their routes, contents, flows, data, and who can see them**. Every task that builds screens has a **Screens** line and its prompt starts with the PAGES.md page numbers to read. If PAGES.md and a prompt disagree, stop and ask me.

## Environment reminder (all tasks)

- Firebase runs **only in the Local Emulator Suite**, with the demo project id `demo-familycare`. No real Firebase project yet. No `firebase login`, `use`, `deploy`, and no `flutterfire configure` against a real project.
- Default emulator ports: Auth 9099, Firestore 8080, Functions 5001, Storage 9199, Emulator UI 4000. Verify in `firebase.json`.
- The Android emulator reaches the Mac at `10.0.2.2`, not `127.0.0.1`. The iOS simulator, Chrome, and macOS use `127.0.0.1`.
- Emulators need Java. Start them with `npx firebase emulators:start` from the project root.
- Fictional data only.
- No new package (Dart or npm) without asking. Approved packages are listed in Task 3a.

## Definition of done (every task)

- [ ] Works as described in the spec, `docs/DATABASE.md`, and `docs/PAGES.md`
- [ ] `dart format --set-exit-if-changed .`, `flutter analyze`, `flutter test` pass
- [ ] Backend tasks: rules and function tests pass against the emulators; indexes added; no `allow ... if true`
- [ ] Screens: loading, empty, error, success states; RTL checked; strings localized
- [ ] No hardcoded colors, strings, secrets
- [ ] Nothing from "Not in v1" was added
- [ ] Diff reviewed by me, committed, status updated here

## Overview

| # | Task | Depends on | Status |
|---|---|---|---|
| 0 | Project preparation | none | done |
| 1 | ~~Analyze the existing prototype~~ (greenfield) | 0 | skipped |
| 2 | App foundation (theme, router, shell, l10n) | 0 | done |
| 3a | Switch to Firebase: remove Supabase, set up emulators | 2 | todo |
| 3b | Core data, security rules, and `createFamilySpace` | 3a | todo |
| 4 | Firebase Authentication (sign in, sign up, reset password) | 3a | todo |
| 5 | Create care space and care-recipient setup | 3b, 4 | todo |
| 6 | Invite family | 5 | todo |
| 7 | Medications: data, rules, and `confirmDose` | 3b | todo |
| 8 | Medications screens | 5, 7 | todo |
| 9 | Dose generation jobs | 7 | todo |
| 10 | Family tasks | 5 | todo |
| 11 | Appointments | 5 | todo |
| 12 | Documents and health records | 11 | todo |
| 13 | Home overview | 8, 10, 11 | todo |
| 14 | Dad's view | 8 | todo |
| 15 | In-app notifications | 8, 10, 11 | todo |
| 16 | Push reminders (FCM) | 9, 15 | todo |
| 17 | Profile and care profile | 5 | todo |
| 18 | Hardening before real data | all | todo |

---

## Task 0: Project preparation (done)

Repo has `AGENTS.md`, `docs/`, `.gitignore`, `.env.example`, git, feature branches.

---

## Task 1: SKIPPED (greenfield project)

There is no prototype and no existing app code to analyze.

---

## Task 2: App foundation (done)

Theme, router with AppShell, English and Arabic localization, shared widgets, config class, tests. Task 3a updates the config class for Firebase.

---

## Task 3a: Switch to Firebase (remove Supabase, set up emulators)

**Goal:** the project uses Firebase on emulators, with no trace of Supabase or Clerk, and the app proves it can talk to each emulator.
**Read:** `AGENTS.md` (all of section 3), `docs/DATABASE.md` (sections 1, 2, 4), `docs/SPEC.md` (Environments).
**Branch:** `feature/firebase-switch`.
**Risk:** FlutterFire normally expects a real Firebase project (`google-services.json`, `GoogleService-Info.plist`). With a **demo project** and emulators there are special steps. The AI must research the current official docs and report, not guess.

**Packages to approve (add only these):**
- Dart: `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions`, `firebase_storage`. Remove `supabase_flutter`.
- npm (root, dev, pinned exactly): `firebase-tools`, `@firebase/rules-unit-testing` plus a test runner and TypeScript if needed (ask). `functions/` has its own `package.json` (firebase-functions, firebase-admin, typescript, pinned).

```
Work on Task 3a from docs/TASKS.md only.

Goal: replace Supabase with Firebase running on the Local Emulator Suite, and remove every trace of Supabase and Clerk.
Context: AGENTS.md (section 3, 3.1), docs/DATABASE.md (sections 1, 2, 4), docs/SPEC.md (Environments).

STEP 1 (read-only): inventory and report.
- Every Supabase or Clerk reference in the repo: pubspec.yaml, lib/, test/, supabase/, package.json, package-lock.json,
  .env.example, .gitignore, README.md, android/ and ios/ config, docs/. List each file and what must change.
- What is currently left from the earlier attempt (for example supabase_flutter, AppConfig keys, supabase/ folder).

STEP 2 (research, using ONLY the official Firebase and FlutterFire docs; show me links, do not guess):
(a) How to run a Flutter app against the Emulator Suite WITHOUT a real Firebase project, using a demo project id
    (demo-familycare). Which files FlutterFire still needs on Android and iOS (google-services.json,
    GoogleService-Info.plist, firebase_options.dart), and whether fake or minimal versions work for a demo project.
    If a real project is unavoidable, say so clearly and stop.
(b) Install and requirements of the Firebase CLI and the emulators: Java version, Node version, how to pin firebase-tools
    in the root package.json and run it with npx.
(c) How to connect Auth, Firestore, Functions, and Storage emulators from Flutter (useAuthEmulator, useFirestoreEmulator,
    useFunctionsEmulator, useStorageEmulator), including the host to use on the Android emulator (10.0.2.2) versus others.
(d) How to keep emulator data between runs (import/export) and which files to put in .gitignore.
(e) Whether Cloud Functions in TypeScript need a particular Node version and how the Functions emulator is configured.

STEP 3: give me a plan listing every file you will create, change, or delete, and every package. Do not code yet.

After I approve, do:
- Delete the Supabase leftovers: supabase/ folder, supabase_flutter, SUPABASE_* and CLERK_* config, Supabase mentions in
  README and .env.example. (They stay in git history.) Ask me before deleting anything that is not clearly Supabase or Clerk.
- Add the approved packages.
- firebase.json, .firebaserc (project demo-familycare), emulators for auth, firestore, functions, storage and the UI,
  firestore.rules and storage.rules that DENY EVERYTHING for now, firestore.indexes.json (empty).
- functions/ TypeScript skeleton with ONE harmless callable function "ping" that returns { ok: true } for any signed-in user.
- lib/core/firebase/: Firebase initialization and emulator connection in debug builds only. Config values come from a config
  class (update AppConfig: USE_FIREBASE_EMULATORS and the emulator host via --dart-define). A release build must never
  silently use emulators.
- Startup error screen distinguishes "Firebase not configured" from "Firebase failed to initialize". In debug only, print
  the real exception (never secrets).
- A debug-only "emulator check" that proves: anonymous or test sign-in works, a Firestore write and read works, the ping
  function responds, a Storage upload works. Mark it clearly as temporary. Do not leave it reachable in release builds.
- Update .gitignore (emulator logs, .firebase/, functions/node_modules, functions/lib, emulator export folder),
  .env.example, and README (how to start emulators and run the app on Android, iOS, Chrome).
- Tests: config parsing, and a widget test for the two startup error states.

Constraints: no real Firebase project, no firebase login/use/deploy, no flutterfire configure against a real project.
No feature screens and no data model yet. Touch only what the plan lists.
Done when: `npx firebase emulators:start` runs, the app starts on an Android emulator (and I can also try Chrome),
the emulator check passes for all four emulators, flutter analyze and flutter test pass, and `git grep -i "supabase\|clerk"` finds nothing outside docs/.
Also create docs/DECISIONS.md with a short entry: "Switched from Supabase + Clerk to Firebase, why, and when".
```

---

## Task 3b: Core data, security rules, and `createFamilySpace`

**Depends on:** 3a. **Read:** `docs/DATABASE.md` (sections 1 to 9), `AGENTS.md` (3.1, 7).
**Touch:** `firestore.rules`, `storage.rules` (leave closed), `firestore.indexes.json`, `functions/`, `firebase-tests/`.

```
Work on Task 3b from docs/TASKS.md only.

Goal: the core data model, security rules, and the createFamilySpace function, fully tested.
Context: docs/DATABASE.md (all sections), AGENTS.md section 3.1 and 7.

Do:
- Security rules for: users, users/{uid}/spaces, spaces, members, recipients, invitations, invitationSecrets
  (no client access at all), audit. Exactly as the access table in DATABASE.md section 5 says.
  Default deny at the end. Field validation (types, allowed keys, enum values, lengths) in the rules.
- Callable function createFamilySpace(spaceName, recipientName, relationshipLabel, fullName):
  authenticated only; one transaction creating users/{uid} if missing (email from the verified Auth token),
  the space, the admin member, the recipient (relationships map), the users/{uid}/spaces mirror, and an audit event;
  refuses a user who already has a space; validates all input.
- Rules tests in firebase-tests/ with @firebase/rules-unit-testing against the emulators, and function tests,
  covering everything in DATABASE.md section 8 that applies to these paths.
- A seed script with fictional users and one fictional space for local testing.
Before writing code, check the current Firebase docs for: the rules limits on get()/exists(), how to run rules tests
and function tests against the emulators (firebase emulators:exec), and how callable functions authenticate.
Report what you found.

Constraints: no Flutter code. No real project. No client write access to members, doses, audit, invitationSecrets.
Done when: all rules and function tests pass with `npx firebase emulators:exec` and the emulator UI shows the seeded data.
First give me a plan listing every file, every rule in plain words, and the decisions you made. Do not code yet.
```

---

## Task 4: Firebase Authentication

**Screens (docs/PAGES.md):** Pages 1 (Sign in) and 2 (Sign up). Decision made: our own forms, built only on `AuthRepository`.
**Depends on:** 3a. **Read:** `AGENTS.md` (3.1), `docs/PAGES.md` (pages 1, 2, section 1), `docs/UI_GUIDE.md`.

```
Screens: read docs/PAGES.md pages 1 and 2, section 1 (roles and redirects).

Goal: real sign in, sign up, sign out, and password reset with Firebase Auth (on the Auth emulator).
Context: AGENTS.md section 3.1, docs/PAGES.md, docs/UI_GUIDE.md.

First, check the current FlutterFire and Firebase Auth docs and report: how email/password sign up, sign in, sign out,
password reset, and email verification work; how the Auth emulator shows verification and reset links.

Do (after I approve the plan):
- AuthRepository interface in domain: signUp(name, email, password), signIn, signOut, sendPasswordReset, a stream of the
  current AuthUser (uid, email, fullName, emailVerified). FirebaseAuthRepository in the data layer (the only place that
  imports firebase_auth). Riverpod auth state.
- go_router redirects as in PAGES.md section 1 (signed out -> /sign-in; no space -> /setup/recipient; role redirects can
  be stubs until Task 5).
- Sign in screen with a "Forgot password" action, and Sign up screen. Our own forms, UI guide styling, all four states,
  localized, friendly error messages (map Firebase error codes).
- Email verification: send the verification email after sign up and show a clear status. Do NOT block the app on it
  (open question Q3 in DATABASE.md) unless I decide otherwise.
- Sign out in a temporary place (Profile placeholder).
- Tests with a fake AuthRepository.
Constraints: no other auth provider, no social login, no phone auth. Do not change security rules.
Done when: I can sign up two users in the emulator, sign in and out, reset a password using the link from the emulator UI,
and the app redirects correctly.
First give me the research and a plan listing every file. Do not code yet.
```

---

## Task 5: Create care space and care-recipient setup

**Screens (docs/PAGES.md):** Page 3 (Care-recipient setup) and the redirect rules in section 1.
**Depends on:** 3b, 4. **Read:** `docs/SPEC.md` (features 1, 2), `docs/DATABASE.md`.

```
Screens: read docs/PAGES.md page 3 and section 1 (redirects).

Goal: after sign up, the user sets up the care recipient and the space is created.
Context: spec features 1-2, DATABASE.md (createFamilySpace).
Do:
- Care-recipient setup screen: name + relationship chips (Dad, Mom, Parent, Partner, Other with text field).
- Call the createFamilySpace function through a repository (data layer). Handle loading, error, double-submit.
- Find "my space" from users/{uid}/spaces. Redirects: no space -> setup; space -> Home (admin, caregiver) or Dad's view (care_recipient).
- After success go to the invite step (Task 6 placeholder), then Home.
- Home shows the recipient's real name and relationship in the care profile card.
Constraints: touch features/auth, features/care_space, core router only. No new rules unless a test proves a gap.
Done when: widget + unit tests pass; manually: new user -> setup -> Home shows their data; documents exist in the emulator UI.
First give me a plan. Do not code yet.
```

---

## Task 6: Invite family

**Screens (docs/PAGES.md):** Page 4 (Invite family setup) and the invitations part of page 7 (Family).
**Depends on:** 5. **Read:** `docs/DATABASE.md` (invitations, invitationSecrets, functions).

```
Screens: read docs/PAGES.md pages 4 and 7 (pending invitations, Invite family action).

Goal: invite family members by email and let them join.
Context: DATABASE.md invitations, invitationSecrets, createInvitation, acceptInvitation; SPEC feature 3.
Do:
- Rules for invitations (admin read, admin may set status = revoked only) and tests. invitationSecrets stays closed to clients.
- Callable createInvitation (admin only, one pending invite per email, random token, only its hash stored) and
  acceptInvitation (token hash, expiry, status, and the caller's VERIFIED Auth email must equal the invitation email;
  creates member + mirror; marks accepted; audit).
- Locally the function must NOT send real email: print the invitation link to the Functions emulator log. Report how a
  real email would be sent later (D3 in DATABASE.md). Do not choose a provider.
- Flutter: invite step (add email, list with remove, skip), "Invite family" and pending invitations on the Family page,
  and the accept flow for an invited user after signing in (link or entering the code).
- Tests: expired, revoked, wrong token, wrong email, unverified email, second pending invite for the same email.
Constraints: the app never writes members. Do not choose an email provider or install an email package.
Done when: I invite a second emulator user, copy the link from the emulator log, accept it, and both users see the same space.
First give me a plan. Do not code yet.
```

---

## Task 7: Medications: data, rules, and `confirmDose`

**Depends on:** 3b. **Read:** `docs/DATABASE.md` (medications, doses, audit, section 5, 6).
**Touch:** backend only.

```
Work on Task 7 from docs/TASKS.md only.

Goal: medications with schedules, dose documents, and safe confirmation.
Context: DATABASE.md medications, doses, audit, confirmDose.
Do:
- Rules for medications (admin and caregiver write, all active members read) with strict field validation including the
  embedded schedules and caregiverUids; rules for doses (read members, NO client writes).
- Callable confirmDose(spaceId, doseId): authenticated; allowed for admin, an assigned caregiver (from the dose's
  caregiverUids), or the recipient's linkedUid; only when status is pending; sets taken, confirmedByUid, server time;
  runs in a transaction so a double tap confirms once; writes an audit event.
- Tests: double confirm, concurrent confirm, wrong user, outsider, non-pending dose, client tries to write a dose,
  invalid medication fields, caregiverUids containing a non-member.
- Seed script additions: a fictional medication with schedules and some fictional doses.
Constraints: backend only; no Flutter code. Keep medication details exactly as entered, no dose advice.
Done when: rules and function tests pass.
First give me a plan. Do not code yet.
```

---

## Task 8: Medications screens

**Screens (docs/PAGES.md):** Page 6 (Medications, 6a, 6b, 6c).
**Depends on:** 5, 7. **Read:** `docs/UI_GUIDE.md` (sections 4, 5, 8), spec feature 5.

```
Screens: read docs/PAGES.md page 6 (including 6a, 6b, 6c).

Goal: medications UI connected to Firestore and confirmDose.
Context: spec feature 5, UI_GUIDE sections 4, 5, 8, DATABASE.md.
Do:
- Medications page with Today / History tabs, doses grouped by time, status chips (icon+text+color), listening to doses
  of the space with limited queries (localDate, pagination for History).
- Add / edit medication: prescription details, multiple times, caregivers, optional photo (stub the photo until Task 12).
  When the schedule changes: deactivate the old schedule and add a new one.
- Medication details view.
- Confirm one dose through the confirmDose function; show who and when; prevent double taps; handle failure honestly
  (never show "taken" if the call failed).
- Show the "enter exactly as prescribed" note. Never suggest doses.
Constraints: feature-first folders, Riverpod, repositories in the data layer, no Firebase imports in presentation.
Done when: tests cover confirm flow and states; manually confirm a seeded dose and see it in History.
First give me a plan. Do not code yet.
```

---

## Task 9: Dose generation jobs

**Depends on:** 7. **Risk:** time zones and daylight saving; scheduled functions locally.

```
Goal: automatically create and expire dose documents.
Context: DATABASE.md doses and functions.
First check the current Firebase docs: how scheduled functions run, how to trigger them manually in the emulator,
and what Cloud Scheduler needs in a real project. Report it. Propose a time zone library for TypeScript and wait for my approval.
Do:
- generateDoses: for active schedules, create doses for the next 7 days in each recipient's time zone, idempotent through
  the deterministic document id.
- markMissedDoses: pending doses older than a grace period become unconfirmed (propose the grace period, I approve).
- Document exactly how to run both locally.
- Tests: daily and weekday recurrence, schedule end dates, inactive schedules, daylight-saving change, running twice
  creates no duplicates, snapshot fields copied correctly.
Constraints: unconfirmed is never treated as taken.
Done when: tests pass and I can trigger both jobs against the emulator.
First give me a plan. Do not code yet.
```

---

## Task 10: Family tasks

**Screens (docs/PAGES.md):** Page 7 (Family: members and tasks). Not in v1: weekly overview, My tasks filter.
**Read:** spec feature 6, `docs/DATABASE.md` (tasks).

```
Screens: read docs/PAGES.md page 7. Do not build the weekly overview or the My tasks filter.

Goal: shared family tasks, rules and UI together.
Do:
- Rules for tasks (admin and caregiver; validation: done requires completedByUid == caller and completedAt == server time;
  reopening clears them) + tests.
- Family page: member cards (from members), task list with checkboxes (48x48 target), add task (title, assignee, due option),
  mark done / reopen.
Done when: tests pass; two emulator users see the same task list.
First give me a plan. Do not code yet.
```

---

## Task 11: Appointments

**Screens (docs/PAGES.md):** Page 8 (Appointments, 8a, 8b), without the document part.
**Read:** spec feature 7, `docs/DATABASE.md` (appointments).

```
Screens: read docs/PAGES.md page 8 (documents are Task 12).

Goal: appointments, rules and UI.
Do:
- Rules for appointments (all active members read, admin and caregiver write, validation) + tests.
- Appointments page: Upcoming / Past visits tabs, add appointment, details view, "Mark appointment done" (explicit completed status).
- Store the appointment time zone; display times correctly.
Done when: tests pass; a past date is NOT shown as completed unless marked done.
First give me a plan. Do not code yet.
```

---

## Task 12: Documents and health records

**Screens (docs/PAGES.md):** Page 8 (documents part) and page 10 (Health records). Decision needed: how the document category is chosen.
**Depends on:** 11. **Read:** `docs/DATABASE.md` (healthRecords, section 4), spec feature 8.

```
Screens: read docs/PAGES.md pages 8 (documents) and 10. Ask me how the category is chosen before coding
(proposed: picked in the upload dialog, default Other).

Goal: attach documents to completed appointments and list them under Health records.
Do:
- storage.rules for spaces/{spaceId}/files and spaces/{spaceId}/photos: only admin and caregiver, allowed content types,
  size limits I approve, using the Firestore membership lookup. Check in the docs how Storage rules read Firestore.
- Rules for healthRecords (admin and caregiver; files entries validated; storagePath inside the space).
- Upload after "Mark done"; open and download WITHOUT getDownloadURL (report what the docs say about secure access and
  propose the approach); remove with confirmation.
- Health records page: records linked to appointments (categories with direct uploads are NOT in v1).
- Enable the medication photo upload with the same rules.
- Tests: another space cannot read or write files; wrong type and too large rejected; care_recipient cannot read records.
Done when: tests pass; a file opens only for authorized members.
First give me a plan. Do not code yet.
```

---

## Task 13: Home overview

**Screens (docs/PAGES.md):** Page 5 (Home), component order matters.
**Depends on:** 8, 10, 11.

```
Screens: read docs/PAGES.md page 5. Keep the component order.

Goal: Home page with real data.
Context: spec feature 4, UI_GUIDE screen guidance for Home.
Do: care-recipient card; medication confirmation summary; task completion summary; next appointment;
"needs attention" medication (only if present); today's medications; family responsibilities; recent activity (from audit); quick actions.
Constraints: reuse existing repositories and providers; no new collections. Keep the number of listeners small (cost) and
use Riverpod select to avoid rebuilds. Report any new index required.
Done when: all four states handled; values match the emulator data.
First give me a plan. Do not code yet.
```

---

## Task 14: Dad's view

**Screens (docs/PAGES.md):** Page 12 (Dad's view) and `docs/UI_GUIDE.md` section 7.
**Depends on:** 8.

```
Screens: read docs/PAGES.md page 12 and docs/UI_GUIDE.md section 7.

Goal: simplified screen for the care recipient.
Do:
- Route for a user whose role is care_recipient (and a preview from the top bar for admin and caregiver).
- Large medication cards (photo, name, dosage, time), "I took this" -> dialog "Yes, I took it" / "Not yet"; only "Yes" calls confirmDose.
- Upcoming appointments, read-only. No navigation bar. Text 20 sp or more, buttons 64 dp or more.
- Make sure the linked recipient account works end to end (linkedUid, how it is linked: report the approach before coding).
Done when: widget tests for the dialog flow; a doubly-tapped confirm only confirms once; care_recipient cannot open any other page.
First give me a plan. Do not code yet.
```

---

## Task 15: In-app notifications

**Screens (docs/PAGES.md):** Page 11 (Notifications) and the top-bar bell.
**Read:** `docs/DATABASE.md` (notifications, functions).

```
Screens: read docs/PAGES.md page 11 and the top bar in section 3.

Goal: in-app notifications list.
Do:
- Rules for users/{uid}/notifications (owner read; owner may update readAt only) and settings/notifications + tests.
  Notifications are created only by functions.
- Firestore-triggered functions create notifications for: dose needing attention, task assigned, appointment upcoming.
  Text must be generic: no drug names or medical details.
- Notifications page: filters All / Medication / Appointments / Tasks, unread dot, mark as read, bell with unread count.
Done when: tests pass; assigning a task creates a notification for the assignee only.
First give me a plan. Do not code yet.
```

---

## Task 16: Push reminders (FCM)

**Depends on:** 9, 15. **Blocked until decisions are made:** needs a real Firebase project (FCM is not emulated), a pay-as-you-go plan for functions, and for iOS an Apple developer key.

```
Goal: push reminders for upcoming doses and appointments.
First, research and report (no code): what FCM needs on Android and iOS, what cannot be tested in the emulators,
what a real Firebase project and billing plan involve, how scheduled sending and token storage should work, and the
privacy rules (generic text only). Propose options and wait for my choice.
Open question to settle first: who is reminded when several caregivers are assigned to one medication.
Then (after my approval): firebase_messaging, device tokens in users/{uid}/devices with rules and tests, a sending function,
user preferences, generic text only, tests.
```

---

## Task 17: Profile and care profile

**Screens (docs/PAGES.md):** Pages 9 (Profile) and 13 (Care profile).

```
Screens: read docs/PAGES.md pages 9 and 13. Do not build permission editing or the onboarding preview.

Goal: Profile and Care profile pages with real data.
Do: user card, care-recipient card, family members list (read-only role display; permission editing is NOT in v1),
link to Health records, notification preferences (users/{uid}/settings/notifications), language setting, sign out,
"preview Dad's view", name change through updateMyProfile.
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
1. Every Firestore path and Storage path has explicit rules, field validation, and tests; list any gap, and any rule that
   is too wide. No allow ... if true anywhere.
2. Every Cloud Function checks authentication, membership, role, and input; list any that trust client data.
3. No secrets or service-account files in the repo or in git history; no emulator-only code reachable in release builds.
4. Rules and function tests all pass; add missing tests (outsider, role limits, cross-space, double confirm).
5. Logging: no health data, emails, or tokens in logs, analytics, or crash reports.
6. Performance and cost review: number of live listeners, queries without limits, missing indexes, rules get() usage.
7. Accessibility, RTL, and text scale pass on every screen against the UI guide checklist.
8. List what is needed before production: a real Firebase project (location D1), App Check, budget alerts, backups and
   retention, pay-as-you-go plan, email provider for invitations, push setup, a privacy policy, a consent model for the
   care recipient, and legal review for the target countries.
9. Audit gap from Task 12: `healthRecord.created` is not written to `audit` yet (no Cloud Function in Task 12); decide
   whether to add a Firestore trigger (and cover created/updated/removed without medical details).
10. Orphaned files: if Storage file deletion fails after a record is deleted, or a client dies mid-upload, the stored file
    can be orphaned; add a cleanup job/process and test it.
11. Known limit from Task 12: Storage rules only see the client-declared content type, not the file bytes; report and
    decide whether a function or signed-upload validation is needed before real data.
Give me a prioritized list of findings with file references.
```

---

## Decisions log (fill in as you go)

| Date | Decision | Why |
|---|---|---|
| | Firebase on the Local Emulator Suite (demo project) for development | No real project yet; safe for fictional data |
| | Switched from Supabase + Clerk to Firebase | Simpler Flutter tooling, built-in push and auth |
| | | |
