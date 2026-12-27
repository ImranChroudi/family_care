# FamilyCare - Data Model (Firebase: Firestore, Auth, Storage, Functions)

> Status: proposed model for v1. Nothing is built yet.
> Firestore has no fixed schema, so **this file is the schema**. Change this file first, then the security rules, then the code. Do not invent collections or fields that are not listed here. If something is missing, ask.
> Read this file before any data, rules, Cloud Functions, or repository work.

## 1. Core conventions

- **Firestore** (Native mode, one default database). **Firebase Auth** for sign in. **Cloud Storage** for files. **Cloud Functions** (TypeScript) for trusted server logic. **FCM** for push (later).
- **Development uses the Firebase Local Emulator Suite only**, with a demo project id (`demo-familycare`). Demo projects have no real resources and talk only to emulators. No real Firebase project exists yet.
- **Users** are identified by the Firebase Auth `uid` (a string). Never use email as an id.
- **Field names** are camelCase. **Timestamps** are Firestore `Timestamp` (UTC). Local clock times are strings like `"08:00"` and always come with the care recipient's IANA time zone (for example `Africa/Casablanca`).
- **Document ids:** auto ids, except where this file says otherwise. No personal data in ids.
- **Everything about a family lives under `spaces/{spaceId}`.** This makes cross-family links impossible by structure and makes rules simple.
- **Default deny.** The last rule in `firestore.rules` and `storage.rules` denies everything. Every path that clients use has an explicit rule **and** a test.
- **Two kinds of writes:**
  - Simple, low-risk data (medications, tasks, appointments, health record metadata, own settings) is written by the app, protected by security rules with field validation.
  - Safety-critical or cross-document data (spaces, members, invitations, doses, notifications, audit, mirrors) is written **only by Cloud Functions**. Rules deny client writes there.
- **The Admin SDK used in Cloud Functions bypasses security rules.** So every function must itself check `request.auth`, the caller's membership and role, and validate all input. Never trust a uid, role, or space id sent by the client without checking.
- **Limits that shape the design:**
  - Rules are not filters: a query must be constrained so that every possible result is allowed. Always query inside `spaces/{spaceId}/...`.
  - A rule evaluation may use at most 10 `get()`/`exists()` calls (20 for batches and transactions), and these are billed as reads even if the request is denied. Keep rules to one membership lookup.
  - Rules cannot hide single fields. Anything a user may not see goes in a different document.
  - There are no foreign keys and no unique constraints. Uniqueness and relations are enforced by document ids, rules, and functions.
- **Never store** passwords, tokens, or medical details in notifications or audit events.

## 2. Structure

```text
users/{uid}                                   private profile
users/{uid}/spaces/{spaceId}                  mirror: which space I belong to (written by functions)
users/{uid}/notifications/{notificationId}    in-app notifications (written by functions)
users/{uid}/settings/notifications            my notification preferences
users/{uid}/devices/{deviceId}                push tokens (Task 16)

spaces/{spaceId}                              the family space
spaces/{spaceId}/members/{uid}                membership, document id = the member's uid
spaces/{spaceId}/recipients/{recipientId}     care recipient(s); v1 creates exactly one
spaces/{spaceId}/invitations/{invitationId}   public part of an invitation
spaces/{spaceId}/medications/{medicationId}   medication + its schedules (embedded)
spaces/{spaceId}/doses/{doseId}               one scheduled dose on one date
spaces/{spaceId}/tasks/{taskId}
spaces/{spaceId}/appointments/{appointmentId}
spaces/{spaceId}/healthRecords/{recordId}     record + attached file metadata (embedded)
spaces/{spaceId}/audit/{eventId}              append-only audit events

invitationSecrets/{invitationId}              top-level, functions only: token hash

Cloud Storage:
spaces/{spaceId}/files/{fileId}               appointment documents (PDF/JPEG/PNG)
spaces/{spaceId}/photos/{fileId}              medication photos (JPEG/PNG)
```

## 3. Collections and fields

"Written by" says who may create or change it. "Rules" means the app, checked by security rules. "Function" means Cloud Functions only.

### `users/{uid}` - written by: function (create), owner (name only)
| Field | Type | Notes |
|---|---|---|
| `fullName` | string | 1-100 chars |
| `email` | string | Copied by the function from the verified Auth token |
| `createdAt`, `updatedAt` | timestamp | |

Readable and writable (name only) by the owner. Nobody else can read it. Other members see a copy of the name in `members/{uid}.displayName`.

### `users/{uid}/spaces/{spaceId}` - written by: function
| Field | Type | Notes |
|---|---|---|
| `spaceId` | string | |
| `spaceName` | string | |
| `role` | string | `admin`, `caregiver`, `care_recipient` |
| `joinedAt` | timestamp | |

Read by the owner. This lets the app find "my space" without a collection-group query. v1: one space per user (the function refuses a second one).

### `spaces/{spaceId}` - written by: function (create), admin (name)
| Field | Type | Notes |
|---|---|---|
| `name` | string | Example "Family of Sara" |
| `createdByUid` | string | |
| `createdAt`, `updatedAt` | timestamp | |

### `spaces/{spaceId}/members/{uid}` - written by: function
| Field | Type | Notes |
|---|---|---|
| `role` | string | `admin`, `caregiver`, `care_recipient` |
| `status` | string | `active`, `suspended`, `removed` |
| `displayName` | string | Copy of the user's name, kept in sync by a function |
| `joinedAt` | timestamp | |

The document id **is** the uid, so a rule can find the caller's membership with one `get()`. Rule: a space always keeps at least one active admin (checked in functions).

### `spaces/{spaceId}/recipients/{recipientId}` - written by: function (create), admin (edit)
| Field | Type | Notes |
|---|---|---|
| `fullName` | string | |
| `dateOfBirth` | timestamp, optional | |
| `timeZone` | string | IANA name, default `Africa/Casablanca` (to confirm) |
| `linkedUid` | string, optional | Set when the recipient has their own account (Dad's view) |
| `relationships` | map `uid -> label` | Example `{ "<uid>": "Dad" }`: how each family member relates to them |
| `createdAt`, `updatedAt` | timestamp | |

v1 allows exactly one recipient per space (the function enforces it).

### `spaces/{spaceId}/invitations/{invitationId}` - written by: function; admin may revoke
| Field | Type | Notes |
|---|---|---|
| `email` | string | Lowercase |
| `role` | string | Role the invitee gets |
| `status` | string | `pending`, `accepted`, `expired`, `revoked` |
| `invitedByUid` | string | |
| `expiresAt` | timestamp | |
| `acceptedAt` | timestamp, optional | |
| `createdAt` | timestamp | |

Admin can read, and can update **only** `status` to `revoked` (rule with `affectedKeys().hasOnly(['status'])`). Only one pending invitation per `(space, email)`: the function checks before creating.

### `invitationSecrets/{invitationId}` - functions only, no client access at all
| Field | Type | Notes |
|---|---|---|
| `spaceId` | string | |
| `email` | string | |
| `tokenHash` | string | Hash of the random token. Never store the raw token |

**Flow:** admin calls `createInvitation` -> function creates both documents and sends the link -> invitee signs in (or signs up) -> calls `acceptInvitation(invitationId, token)` -> function checks the token hash, expiry, status, and that the caller's **verified** Auth email equals the invitation email -> creates the member document, the `users/{uid}/spaces` mirror, marks the invitation `accepted`, writes an audit event.

### `spaces/{spaceId}/medications/{medicationId}` - written by: rules (admin, caregiver)
| Field | Type | Notes |
|---|---|---|
| `recipientId` | string | A recipient of this space |
| `name` | string | |
| `prescribedDosage` | string | Exactly as prescribed. The app never suggests doses |
| `instructions` | string, optional | From the prescription |
| `startDate`, `endDate` | timestamp, optional | |
| `photoPath` | string, optional | Must start with `spaces/{spaceId}/photos/` |
| `status` | string | `active`, `paused`, `ended` |
| `caregiverUids` | list of string | Assigned caregivers (active members) |
| `schedules` | list of map | See below |
| `createdByUid` | string | |
| `createdAt`, `updatedAt` | timestamp | |

Each schedule item: `id` (string), `localTime` (`"HH:mm"`), `recurrenceType` (`daily` or `weekdays`), `weekdays` (list of ints 1-7, Monday = 1, only for `weekdays`), `startDate` (timestamp), `endDate` (optional), `active` (bool).
When a prescription changes, set the old schedule `active: false` and add a new one with a new `id`. Never rewrite history.

### `spaces/{spaceId}/doses/{doseId}` - written by: function only
Document id = `{medicationId}_{scheduleId}_{yyyyMMddHHmm}` (UTC), so generating the same dose twice cannot create a duplicate.

| Field | Type | Notes |
|---|---|---|
| `medicationId`, `scheduleId`, `recipientId` | string | |
| `medicationName`, `prescribedDosage` | string | **Snapshot** at generation time, so history stays accurate |
| `caregiverUids` | list of string | Snapshot of assigned caregivers, used for "my doses" queries |
| `scheduledAt` | timestamp | The real instant (UTC) |
| `localDate` | string | `yyyy-MM-dd` in the recipient's time zone |
| `status` | string | `pending`, `taken`, `unconfirmed` |
| `confirmedByUid` | string, optional | Set only with `taken` |
| `confirmedAt` | timestamp, optional | Server time |

Rules: **a missing confirmation is never treated as taken.** A scheduled job moves old `pending` doses to `unconfirmed`. A dose is confirmed once; `confirmDose` refuses anything that is not `pending`.

### `spaces/{spaceId}/tasks/{taskId}` - written by: rules (admin, caregiver)
| Field | Type | Notes |
|---|---|---|
| `title` | string | 1-120 chars |
| `description` | string, optional | |
| `recipientId` | string, optional | |
| `assignedToUid` | string, optional | An active member |
| `appointmentId` | string, optional | An appointment of this space |
| `dueAt` | timestamp, optional | |
| `status` | string | `open`, `done`, `cancelled` |
| `completedByUid`, `completedAt` | optional | Set when `done` (must equal the caller and server time); cleared when reopened |
| `createdByUid`, `createdAt`, `updatedAt` | | |

### `spaces/{spaceId}/appointments/{appointmentId}` - written by: rules (admin, caregiver)
| Field | Type | Notes |
|---|---|---|
| `recipientId` | string | |
| `title` | string | |
| `clinicianName`, `location`, `notes` | string, optional | |
| `startsAt` | timestamp | |
| `timeZone` | string | |
| `caregiverUids` | list of string | Accompanying caregivers |
| `status` | string | `scheduled`, `completed`, `cancelled` |
| `completedAt`, `completedByUid` | optional | Marking **done** is an explicit action: a past date alone is not "completed" |
| `createdByUid`, `createdAt`, `updatedAt` | | |

### `spaces/{spaceId}/healthRecords/{recordId}` - written by: rules (admin, caregiver)
One record can hold notes, files, or both. It is linked to its appointment, never copied.
In v1 the app creates one record per uploaded document (one file entry) for a completed appointment.

| Field | Type | Notes |
|---|---|---|
| `recipientId` | string | Must exist in the same space |
| `appointmentId` | string, optional | Must exist in the same space if present |
| `title` | string | Defaults to the original file name, editable in the upload dialog; max 255 |
| `category` | string | `prescription`, `doctor_note`, `medical_history`, `other` |
| `recordDate` | timestamp, optional | |
| `notes` | string, optional | Max 1000 |
| `files` | list of map (1-5 entries in rules; v1 uses 1) | `fileId`, `storagePath`, `originalName`, `contentType`, `sizeBytes`, `uploadedByUid`, `uploadedAt` |
| `createdByUid`, `createdAt`, `updatedAt` | | `createdAt`/`updatedAt` are server timestamps |

Rules:
- Read, create, update, delete: active `admin` and `caregiver` only. `care_recipient` cannot read or write health records or their files.
- Every `storagePath` must be exactly `spaces/{spaceId}/files/{fileId}` (checked in the rule). Direct uploads into a category without an appointment are not in v1.
- `files` is immutable after creation. Updates may affect only `title`, `category`, `notes`, `recordDate` and `updatedAt`.
- Each file entry is validated: `contentType` is `application/pdf`, `image/jpeg` or `image/png`; `sizeBytes` is 1 to 10 MB; `uploadedByUid == request.auth.uid`; `uploadedAt` is a client timestamp within 10 minutes of `request.time` (server timestamps are not supported inside arrays). Top-level `createdAt` is the authoritative server time.
- Removing a document deletes its health record and then its Storage file.

### `spaces/{spaceId}/audit/{eventId}` - written by: function only, append-only
`action` (for example `dose.confirmed`, `member.invited`, `invitation.accepted`, `task.completed`, `appointment.completed`, `healthRecord.created`), `actorUid`, `entityType`, `entityId`, `createdAt`. No medical details. Admins can read. Nobody can update or delete.

### `users/{uid}/notifications/{notificationId}` - written by: function
`type` (`medication`, `task`, `appointment`, `invitation`), `title`, `message` (generic, no drug names), `relatedType`, `relatedId`, `spaceId`, `readAt` (optional), `createdAt`. The owner can read, and can update **only** `readAt`.

### `users/{uid}/settings/notifications` - written by: owner
A map of `type -> { inApp: bool, push: bool, email: bool }` for the four types. Owner read/write with validation.

### `users/{uid}/devices/{deviceId}` - written by: owner (Task 16)
`token`, `platform`, `updatedAt`.

## 4. Cloud Storage

- Paths: `spaces/{spaceId}/files/{fileId}` (documents) and `spaces/{spaceId}/photos/{fileId}` (medication photos).
- Approved size limits: **10 MB for documents** (`10 * 1024 * 1024` bytes) and **5 MB for medication photos** (`5 * 1024 * 1024` bytes).
- Storage rules check the Firestore membership (`firestore.get`) and the role (admin or caregiver), the content type (`application/pdf`, `image/jpeg`, `image/png` for documents; JPEG/PNG for photos) and the size. Each evaluation uses at most 1 Firestore membership lookup (one `firestore.get` on the caller's own membership document; platform limit is 2).
- Task 12a enables `spaces/{spaceId}/files`: read, create and delete only (no update/overwrite) for active admins and caregivers. `spaces/{spaceId}/photos` stays default-deny until Task 12b.
- **Do not use `getDownloadURL()` for health documents.** Those links carry a long-lived token and anyone who gets the link can open the file. Read file bytes through the authenticated SDK instead (`Reference.getData()` with a max size, or `Reference.writeToFile()` for a local copy), never via a download URL. Images are shown from bytes in memory. Any temporary file for the system viewer lives in the app-private temporary directory, is deleted after use, and all temporary files are cleared at sign out.
- Upload order: upload the Storage file first, then create the Firestore health record; if the record write fails, delete the uploaded file. Remove order: delete the health record first, then the Storage file; if the file delete fails, log it without file names or personal data.

## 5. Who can do what (security rules in plain words)

Roles: **admin** (family organizer), **caregiver**, **care_recipient** (Dad's view). "Member" means an **active** member of that space.

| Path | Read | Write |
|---|---|---|
| `users/{uid}` | Owner | Owner (name only); created by function |
| `users/{uid}/spaces/*` | Owner | Function only |
| `spaces/{id}` | Members | Admin updates name; create by function |
| `members/*` | Members | Function only |
| `recipients/*` | Members | Admin edits; create by function |
| `invitations/*` | Admin | Function creates; admin may set `status = revoked` only |
| `invitationSecrets/*` | **Nobody** | Function only |
| `medications/*` | Members (including care_recipient) | Admin, caregiver, with validation |
| `doses/*` | Members | **Function only** (`confirmDose`, generation, missed-dose job) |
| `tasks/*` | Admin, caregiver | Admin, caregiver, with validation |
| `appointments/*` | Members | Admin, caregiver, with validation |
| `healthRecords/*` | Admin, caregiver | Admin, caregiver, with validation |
| `audit/*` | Admin | Function only; never update or delete |
| `users/{uid}/notifications/*` | Owner | Function creates; owner updates `readAt` only |
| `users/{uid}/settings/*`, `devices/*` | Owner | Owner, with validation |
| Storage files and photos | Admin, caregiver | Admin, caregiver, type and size limits |
| Everything else | No | No |

**Dose confirmation** goes only through `confirmDose`: allowed for an admin, an assigned caregiver, or the recipient's linked account; only when the dose is `pending`; the server sets `confirmedByUid` and `confirmedAt`; it writes an audit event; it runs in a transaction so a double tap confirms once.

### Rules skeleton (the AI refines it, with tests)

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function signedIn() { return request.auth != null; }
    function memberPath(spaceId) {
      return /databases/$(database)/documents/spaces/$(spaceId)/members/$(request.auth.uid);
    }
    function isActiveMember(spaceId) {
      return signedIn() && exists(memberPath(spaceId)) && get(memberPath(spaceId)).data.status == 'active';
    }
    function roleOf(spaceId) { return get(memberPath(spaceId)).data.role; }
    function isAdmin(spaceId)  { return isActiveMember(spaceId) && roleOf(spaceId) == 'admin'; }
    function canManage(spaceId){ return isActiveMember(spaceId) && roleOf(spaceId) in ['admin', 'caregiver']; }

    match /spaces/{spaceId}/tasks/{taskId} {
      allow read: if canManage(spaceId);
      allow create, update: if canManage(spaceId);   // plus field validation
      allow delete: if false;
    }

    // ... one block per path in the table above ...

    match /{document=**} { allow read, write: if false; }
  }
}
```

Reduce `get()` calls: each helper call may count against the limit, so write rules that look the member document up once per rule where possible, and check the limit in tests.

## 6. Cloud Functions

All callable functions require authentication and validate every input. Region: same as the database.

| Function | Type | What it does |
|---|---|---|
| `createFamilySpace(spaceName, recipientName, relationshipLabel, fullName)` | callable | In one transaction: creates `users/{uid}` if missing (email from the Auth token), the space, the admin member, the recipient (with relationship), the `users/{uid}/spaces` mirror, an audit event. Refuses if the user already has a space |
| `createInvitation(spaceId, email, role)` | callable | Admin only. One pending invitation per email. Creates the invitation and its secret, sends the link (locally: log only) |
| `acceptInvitation(invitationId, token)` | callable | Validates token hash, expiry, status, verified email; creates member and mirror; marks accepted; audit |
| `confirmDose(spaceId, doseId)` | callable | See section 5 |
| `updateMyProfile(fullName)` | callable | Updates `users/{uid}` and every `members/{uid}.displayName` copy |
| `generateDoses` | scheduled | Creates doses for the next 7 days from active schedules in each recipient's time zone. Idempotent (deterministic ids) |
| `markMissedDoses` | scheduled | `pending` doses past the grace period become `unconfirmed` |
| notification triggers | Firestore triggers | Create generic notifications for doses needing attention, task assignment, upcoming appointments |

## 7. Indexes

Queries that combine an equality filter with a sort on another field need composite indexes in `firestore.indexes.json`. Expected ones: doses by `localDate` + `scheduledAt`; doses by `status` + `scheduledAt`; tasks by `status` + `dueAt`; appointments by `status` + `startsAt`; notifications by `type` + `createdAt`. The AI lists the real ones from the queries it writes.

## 8. Required tests

- **Rules tests** (`@firebase/rules-unit-testing` against the Firestore and Storage emulators):
  - Signed-out users can do nothing.
  - A user from another space cannot read or write anything in this space, on every path.
  - A care_recipient cannot read tasks, health records, audit, or invitations, and cannot write medications.
  - A caregiver cannot read invitations or audit, and cannot revoke invitations.
  - Clients cannot write `doses`, `members`, `audit`, `invitationSecrets`, or others' notifications.
  - Field validation: wrong types, extra fields, bad status values, `storagePath` outside the space.
  - Storage: wrong type, too large, other space.
- **Function tests** (emulator): `confirmDose` double confirm, wrong user, non-pending; `createFamilySpace` makes exactly the expected documents and refuses a second space; invitation expired, revoked, wrong token, wrong email; dose generation twice makes no duplicates; time zone and daylight-saving cases.

## 9. Decisions and open questions

- **D1: Firestore location.** It cannot be changed later. Propose a European region such as `eur3` for users in Morocco and Europe. Confirm before creating a real project.
- **D2: name copies.** `displayName` in `members` is a denormalized copy because rules cannot hide fields of `users`. `updateMyProfile` keeps it in sync.
- **D3: invitation emails.** Firebase has no built-in custom email sending. Locally the function only logs the link. For production choose a provider or a Firebase extension (check its billing requirements).
- **D4: files for the care recipient.** Default: care_recipient does **not** read health records (Dad's view does not need them). Confirm.
- **Q1:** grace period before a pending dose becomes `unconfirmed`.
- **Q2:** what happens to a space if the last admin leaves or deletes the account?
- **Q3:** require a verified email before using the app, or only before accepting an invitation?
- **Q4:** how are scheduled functions triggered during local development? The AI must check the docs and document the answer.

## 10. Security requirements before real data

- Create a real Firebase project only after review. Turn on **App Check**, budget alerts, and a backup/retention plan.
- All rules and function tests pass; no `allow ... if true` anywhere.
- No secrets in the app or in Git. Function secrets use the supported secret mechanism (check docs).
- Cloud Functions need the pay-as-you-go plan on a real project. Plan for that cost.
- A consent and access model for the care recipient, a privacy policy, and legal review for the target countries.
- Fictional emulator data must never be mixed with real medical information.
