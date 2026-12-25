# FamilyCare - Product Spec v1

> Status: greenfield. No prototype and no app code exist yet. The pages and flows described in this spec are the design target for v1.
> v1 is a working app with real accounts, real data, and real reminders.
> **Current development phase: everything runs on the Firebase Local Emulator Suite** (demo project, no real Firebase project yet). See "Environments" below.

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
- **Backend: Firebase.**
  - **Auth:** Firebase Authentication (email and password in v1, password reset, email verification; Google sign-in later)
  - **Database:** Cloud Firestore, protected by security rules (see `docs/DATABASE.md`)
  - **Files:** Cloud Storage (private; documents and medication photos)
  - **Server logic:** Cloud Functions in TypeScript (create space, invitations, dose confirmation, scheduled dose jobs, notification triggers)
  - **Push:** Firebase Cloud Messaging (later, Task 16)
- **Languages:** to confirm (e.g. Arabic, French, English)
- **Privacy:** health data is sensitive; encrypt in transit and at rest (Firebase default), restrict access to members of the same care space only, enforced by security rules and functions

## Environments

| Environment | Status | Backend | Data |
|---|---|---|---|
| **Local** | **In use now** | Firebase Local Emulator Suite, demo project `demo-familycare` | Fictional data only |
| Dev/staging | Not created yet | A real Firebase project (later) | Fictional data only |
| Production | Not created yet | Its own Firebase project (later) | Real data, only after the security review |

### Local development setup (current)
- Emulators (Auth, Firestore, Functions, Storage, Emulator UI) are started with `npx firebase emulators:start` from the project root. The Firebase CLI is a pinned dev dependency. The emulators need Java installed.
- Default ports: Auth 9099, Firestore 8080, Functions 5001, Storage 9199, Emulator UI 4000 (verify in `firebase.json`).
- **The host depends on where the Flutter app runs:** iOS simulator, Chrome, and macOS use `127.0.0.1`. The **Android emulator uses `10.0.2.2`**. A real phone uses the Mac's local network IP.
- Emulator data is disposable. Fictional seed data comes from a seed script. Real medical information is never entered anywhere until the security review is done.
- A demo project id (`demo-...`) means no real Firebase resources are used. The AI must never run `firebase login`, `use`, or `deploy`, and never run `flutterfire configure` against a real project, without my explicit approval.
- Invitation emails are not sent locally: the invitation function prints the link to the Functions emulator log.
- Scheduled functions (dose generation, missed-dose check) must have a documented way to run manually in the emulator.
- Push notifications (FCM) are not emulated. Task 16 needs a real Firebase project and device.

### Rules for this phase
- Do **not** create or use a real Firebase project, and do not use real credentials or production keys.
- Use fictional data only.
- Code reads Firebase configuration from a config class, so moving to a real project later changes configuration, not code.
- A release build must never silently connect to emulators.

## Rules the app must follow
- Medication details come from a healthcare professional's prescription; the app records them and never suggests doses.
- Each scheduled dose time is confirmed independently and the confirmation is stamped with who confirmed it and when.
- Only members of a care space can see its data.
- All development and test data is fictional (emulator seed script, tests). Real medical information is never used before the security review.

## Success criteria
- A new caregiver can sign up, set up the care recipient, and add a first medication in under 3 minutes.
- An invited family member can join and see the same medications, tasks, and appointments.
- A dose reminder reaches the right caregiver at the scheduled time, and a confirmation appears for the whole family within a few seconds.
- A care recipient can confirm a dose in Dad's view in two taps.
- Data and attached documents are still there after the app is closed and reopened.

## Open questions
- Which launch languages?
- When do we create the real Firebase project (dev/staging), which region (it cannot be changed later), and who owns the billing account?
- How are invitation emails sent in production (provider or Firebase extension)?
- How are push notifications tested, and who gets the reminder when several caregivers are assigned to one medication?
- Is a verified email required before using the app, or only before accepting an invitation?
- Can the care recipient read health records? (default: no)
- How long is medication history kept?
- What happens to a care space if the admin leaves?
