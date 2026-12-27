# FamilyCare - Pages and Navigation (v1)

> Source of truth for **which screens exist, their routes, contents, flows, data, and who can see them**.
> Read the page numbers named in your task before building any screen. Use `docs/UI_GUIDE.md` for how it looks and `docs/DATABASE.md` for the data.
> This is a greenfield app: there is no prototype and no fictional "El Amrani" data. Everything shown comes from the database for the signed-in user's family space.
> If a page here conflicts with `docs/SPEC.md` ("Not in v1"), the spec wins and the item is listed under "Not in v1" for that page.

## 1. Roles and who sees what

| Role | Sees |
|---|---|
| `admin` (family organizer) | Everything below |
| `caregiver` | Everything except admin-only actions (invite, remove members, change roles) |
| `care_recipient` | **Only Dad's view** (page 12). After sign in, always redirect there. No other page is reachable |
| Signed out | Sign in, Sign up |

Router redirects (go_router):
- Signed out -> `/sign-in`.
- Signed in, no family space yet -> `/setup/recipient`.
- Signed in with a space -> `/home` (admin, caregiver) or `/dads-view` (care_recipient).

## 2. Route map

| # | Page | Route | Who |
|---|---|---|---|
| 1 | Sign in | `/sign-in` | signed out |
| 2 | Sign up | `/sign-up` | signed out |
| 3 | Care-recipient setup | `/setup/recipient` | signed in, no space |
| 4 | Invite family (setup step) | `/setup/invite` | admin, during setup |
| 5 | Home | `/home` | admin, caregiver |
| 6 | Medications | `/medications` | admin, caregiver |
| 6a | Add medication | `/medications/new` | admin, caregiver |
| 6b | Medication details | `/medications/:id` | admin, caregiver |
| 6c | Edit medication | `/medications/:id/edit` | admin, caregiver |
| 7 | Family | `/family` | admin, caregiver |
| 8 | Appointments | `/appointments` | admin, caregiver |
| 8a | Add appointment | `/appointments/new` | admin, caregiver |
| 8b | Appointment details | `/appointments/:id` | admin, caregiver |
| 9 | Profile | `/profile` | admin, caregiver |
| 10 | Health records | `/health-records` | admin, caregiver |
| 11 | Notifications | `/notifications` | admin, caregiver |
| 12 | Dad's view | `/dads-view` | care_recipient; preview for admin, caregiver |
| 13 | Care profile | `/care-profile` | admin, caregiver |

Add task and Add medication photo pickers open as bottom sheets or dialogs, not separate routes.

## 3. Navigation structure

```text
Signed out:   Sign in <-> Sign up
Sign up -> Care-recipient setup -> Invite family -> Home
Sign in -> Home

Shell (bottom bar on mobile, sidebar on wide screens)
├── Home
├── Medications
│   ├── Add medication
│   └── Medication details -> Edit
├── Family (members + tasks)
├── Appointments
│   ├── Add appointment
│   └── Appointment details -> Mark done -> Add documents
├── Profile
│   └── Health records   (sidebar entry on wide screens)
└── (wide only) Health records

Top bar (all shell pages):  title | Notifications bell | "Preview Dad's view"
Home / Profile -> Care profile
Care profile -> Dad's view, Health records
Home quick actions -> Medications, Family tasks, Appointments, Health records
```

- Mobile bottom bar (5): Home, Medications, Family, Appointments, Profile.
- Wide screens (900 dp or more): sidebar with the same five plus Health records.
- Dad's view has no navigation bar.

## 4. Pages

### 1. Sign in
**Route:** `/sign-in` | **Task:** 4 | **Data:** Firebase Auth through `AuthRepository`
- Email and password fields, a **Sign in** button, a link to Sign up, show/hide password, friendly error messages.
- Flow: Sign in -> redirect rules in section 1.
- Our own forms, built only on `AuthRepository`. The screen never imports a Firebase package.
- **Forgot password** link: sends a reset email (in the emulator the link appears in the Emulator UI). Friendly messages for wrong password, unknown email, and too many attempts.

### 2. Sign up
**Route:** `/sign-up` | **Task:** 4 | **Data:** Firebase Auth through `AuthRepository`
- Name, email, password, a link back to Sign in. A verification email is sent after sign up; show its status clearly (the app is not blocked by it in v1, to confirm).
- Flow: Sign up -> `/setup/recipient`.

### 3. Care-recipient setup
**Route:** `/setup/recipient` | **Task:** 5 | **Data:** callable `createFamilySpace` -> `users`, `spaces`, `members`, `recipients`
- Care recipient's name; relationship as chips: Dad, Mom, Parent, Partner, Other loved one (Other opens a text field).
- Save creates the whole care space in one call. Then go to `/setup/invite`.
- Step indicator (1 of 2).

### 4. Invite family (setup step)
**Route:** `/setup/invite` | **Task:** 6 | **Data:** callable `createInvitation`, `invitations`
- Email field with **Add**; list of added emails, each with a remove button; support several; **Continue** and **Skip for now** both go to `/home`.
- Added emails are only saved and sent when the user continues. Nothing is sent before.
- Locally no real email is sent: the invitation link is printed in the Functions emulator log.

### 5. Home
**Route:** `/home` | **Task:** 13 | **Data:** recipients, doses, tasks, appointments, audit
Order of components (most urgent first):
1. Greeting and care-recipient profile card (links to Care profile).
2. Medication confirmation summary (doses confirmed today / total).
3. Family task completion summary.
4. Next appointment.
5. "Needs attention" medication, only if a dose is overdue or unconfirmed.
6. Today's medication list (status chips).
7. Family responsibilities (open tasks and who owns them).
8. Recent activity (from `audit`, generic wording).
9. Quick actions: medication, task, appointment, health records.
- Navigation: Home -> Medications, Family tasks, Appointments, Health records.
- All four states required.

### 6. Medications
**Route:** `/medications` | **Tasks:** 7, 8, 9 | **Data:** medications (schedules embedded), doses; callable `confirmDose`
- Tabs: **All medications**, **Today's schedule** and **History**.
- **All medications** tab: lists every medication document in the space (Active / Paused / Ended), even before any dose is generated. Each item: name, prescribed dosage, instructions, active schedule times, status chip, assigned caregivers. Tapping opens 6b. Includes loading, empty, error, and offline states.
- **Today's schedule** and **History** tabs list doses. Each dose item: name, prescribed dosage, instructions, time, status chip (Taken / Pending / Not confirmed), assigned caregivers.
- **Confirm** on a pending dose: each scheduled time is confirmed independently, shows who and when, no double confirm.
- **Add medication** button -> 6a.
- **6a Add medication:** prescription details (name, dosage, instructions as written on the prescription) -> one or more scheduled times -> responsible caregivers -> optional photo -> Save. Show the note "Enter details exactly as written on the prescription."
- **6b Medication details:** all fields, schedules, caregivers, recent doses, **Edit** button.
- **6c Edit:** same form as 6a. When the schedule changes, the old schedule is deactivated and a new one is created.
- Photo upload is enabled in Task 12 (storage rules). Until then the field is hidden.

### 7. Family
**Route:** `/family` | **Tasks:** 6, 10 | **Data:** members (display names), invitations, tasks
- Member cards (name, role, avatar).
- Pending invitations (email, status) instead of the prototype's "previewed emails". Admin can revoke.
- Task list with an assignee on each task and a checkbox (48x48) to mark done or reopen.
- **Add task** (bottom sheet): title, person, due option (today, tomorrow, this week, pick a date) -> **Assign**.
- **Invite family** action (admin only) opens the same email-list flow as page 4.
- Flow: Family -> Add task -> Enter title -> Select person and due option -> Assign. Family -> task checkbox -> done or reopen.
- **Not in v1:** the "sample weekly overview" and a "My tasks" filter.

### 8. Appointments
**Route:** `/appointments` | **Tasks:** 11, 12 | **Data:** appointments, healthRecords, Cloud Storage
- Tabs: **Upcoming** and **Past visits**.
- Card: name, doctor, date, time, location, accompanying caregiver, status chip.
- **Add appointment** -> 8a: name, doctor, date, time, location, accompanying caregiver(s), notes -> Save.
- **8b Appointment details:** all fields; **Mark appointment done** (explicit action; a past date alone is not "done").
- After done: **Add document** -> pick a PDF or image (JPEG/PNG) -> upload -> shown in "Related documents" with view, download, remove (remove asks for confirmation).
- Flow: Appointments -> select appointment -> Mark done -> Add document -> select file.
- Documents are saved for real (private storage), unlike the prototype.

### 9. Profile
**Route:** `/profile` | **Task:** 17 | **Data:** users, members, `users/{uid}/settings/notifications`
- User name and role label (Administrator / Caregiver).
- Care-recipient card (links to Care profile).
- "Preview Dad's view".
- Family members list with their roles (read only). **Not in v1:** editing permissions.
- Link to Health records.
- Notification preferences (medication, task, appointment; in-app, push).
- Privacy information, language, account (sign out, account info from Firebase Auth).
- **Not in v1:** the "explore the original onboarding preview" option.

### 10. Health records
**Route:** `/health-records` | **Task:** 12 | **Data:** healthRecords, Cloud Storage
- A category list (Prescriptions, Doctor's notes, Medical history, Other) with counts, then the records inside each.
- Records come from documents added to completed appointments. Opening a record goes to its appointment details (one record, not a copy).
- Lock icon and a short privacy note.
- **Not in v1:** uploading directly into a category without an appointment.
- Access: Home quick action, Profile, wide-screen sidebar.
- Decision needed in Task 12: when a document is attached to an appointment, how is its category chosen? Proposed default: the user picks the category in the upload dialog, default "Other".

### 11. Notifications
**Route:** `/notifications` | **Tasks:** 15, 16 | **Data:** `users/{uid}/notifications`, `users/{uid}/settings/notifications`
- Filter chips: **All**, **Medication**, **Appointments**, **Tasks**.
- Unread items show a dot and bold title; tap to mark read.
- Real loading and error states.
- Access: bell icon in the top bar (with an unread count).
- Text is generic. No drug names or medical details.

### 12. Dad's view
**Route:** `/dads-view` | **Task:** 14 | **Data:** doses, medications, appointments
- Large medication cards: photo, name, dosage, time.
- Reminder banner for the next dose ("Next: 8:00 PM").
- **I took this** -> dialog "Did you take [name] at [time]?" -> **Yes, I took it** / **Not yet**. Only "Yes" confirms.
- Upcoming appointments, read only.
- Button **Back to family view** is shown only to admin or caregiver previewing.
- Flow: top bar -> Preview Dad's view -> I took this -> Confirm.
- For the care_recipient role this is a real separate account's screen (the user linked in `recipients.linkedUid`), not a fictional preview.
- Follow `docs/UI_GUIDE.md` section 7 exactly.

### 13. Care profile
**Route:** `/care-profile` | **Task:** 17 | **Data:** recipients (with the relationships map)
- The care recipient's name and relationship (as set during setup), time zone, optional date of birth.
- Shortcuts to Dad's view and Health records.
- Admin can edit name and relationship.
- Access: Home care-recipient card or Profile.

## 5. States every page must handle

Loading (skeleton), empty (message + action), error (message + Retry), success. Offline banner on data pages. Details in `docs/UI_GUIDE.md` section 5.

## 6. Cross-cutting rules for the screens

- Every list and summary uses the signed-in user's real family space. Never fake or placeholder data in the app (test data is only in the emulator seed script and tests).
- Role checks in the UI are for convenience only. Firestore security rules and Cloud Functions are what actually protect data.
- Strings are localized. Layout is RTL-safe.
- Status is always icon + text + color.
