# FamilyCare - AI Rules

Read this file and `docs/SPEC.md` before every task. If a rule here conflicts with a request, stop and ask me.
Work only on the task I name from `docs/TASKS.md`. Do not start other tasks.


remember after each modification , task , write an commit message for me 

Which doc to read:
- Any data, rules, or Cloud Functions work: `docs/DATABASE.md` first.
- Any screen or widget: `docs/PAGES.md` (the matching page) and `docs/UI_GUIDE.md` first.

## 1. Project context
- FamilyCare is a Flutter app where a family shares the care of a loved one: medications, tasks, appointments, visit documents, notifications, and a simplified "Dad's view" for the care recipient.
- This is a **greenfield** project: there is no prototype and no fictional data. The repo started from the default Flutter template.
- Backend: **Firebase** (Auth, Firestore, Cloud Storage, Cloud Functions, later FCM). Any leftover code, packages, config, or docs from the previous local backend must be removed, not extended.
- `docs/SPEC.md` is the source of truth for scope. If a feature is not in it, do not build it. Never build anything under "Not in v1".

## 2. How to work (process)
- One task per session. Do not combine features.
- **Plan first:** give a short plan (files to change, steps, risks) and wait for my approval before coding.
- Touch only the files needed for the task. List them in the plan. If you need another file, ask.
- If anything is unclear, ask. Do not guess. Check the current official docs instead of relying on memory for Firebase, FlutterFire, and CLI details.
- Never add, remove, or upgrade a package (Dart or npm) without asking first.
- Keep changes small and reviewable. If a diff grows beyond one clear purpose, stop and split it.
- When done, report: what changed, which files, how to test it, and **what you could not verify** (for example, not run on a device).
- Do not commit and do not create branches. I do that.

## 3. Tech stack (fixed)
- Flutter stable, Dart 3, null safety.
- State management: **Riverpod** only.
- Navigation: **go_router**.
- Models: **freezed + json_serializable**.
- Firebase for Flutter (FlutterFire): `firebase_core`, `firebase_auth`, `cloud_firestore`, `cloud_functions`, `firebase_storage`. `firebase_messaging` only in Task 16, `firebase_app_check` only in Task 18.
- Cloud Functions: **TypeScript** (strict) with the Firebase Functions SDK, Node version as required by the current Firebase docs.
- Firebase CLI: installed as a pinned dev dependency in the root `package.json` and used with `npx firebase`. Never rely on `npx` downloading an unpinned version.
- Emulators need Java installed (check the current requirement in the Firebase docs).
- Local settings: shared_preferences. Sensitive values: flutter_secure_storage.

### 3.1 Firebase rules (critical)
- **No real Firebase project exists in this phase.** Use the demo project `demo-familycare` and the **Local Emulator Suite** only (Auth, Firestore, Functions, Storage, UI). Never run `firebase login`, `firebase use`, `firebase deploy`, or `flutterfire configure` against a real project without my explicit approval.
- Debug builds connect to the emulators. A release build must never silently connect to emulators, and must fail loudly if Firebase is not configured for production.
- Firebase SDKs are used **only in the `data` layer** and in the startup code in `lib/core/firebase/`. Screens, providers outside data, and the domain layer never import Firebase packages. Wrap Firebase Auth behind an `AuthRepository` interface.
- **`docs/DATABASE.md` is the schema.** Do not invent collections, fields, or paths. To change the model: change the doc first, then `firestore.rules` / `storage.rules`, then code and tests.
- **Security rules are default deny.** Every path used by the app has an explicit rule, field validation, and a rules test. Never write `allow ... if true`, never weaken a rule to make a test or a screen work.
- **Rules are not filters.** Always query inside `spaces/{spaceId}/...` with constraints that match what the rules allow. Keep to the `get()`/`exists()` limits and keep rules cheap (they are billed as reads).
- **Cloud Functions use the Admin SDK, which bypasses rules.** Every function must check `request.auth`, the caller's membership and role, and validate all input. Never trust a uid, role, or space id sent by the client. Use transactions for multi-document changes and write an audit event for sensitive actions.
- **Only Cloud Functions write:** `members`, `invitations` (create), `invitationSecrets`, `doses`, `audit`, notifications, and the `users/{uid}/spaces` mirror. Clients never write these.
- Dose confirmation only through the `confirmDose` function. Space creation only through `createFamilySpace`.
- Firebase client config values are not secrets, but keep them in a config class, not scattered in code. Real secrets (email provider keys and so on) never go in the app or in Git. Use the supported secret mechanism for functions (check docs).
- **Health documents:** never use `getDownloadURL()` links for them. Read file bytes through the authenticated SDK or short-lived links from a function.
- Firestore indexes live in `firestore.indexes.json`. Add one for every composite query.
- Emulator data is disposable. Fictional seed data only, in a seed script, never real information.

### 3.2 Material imports
- This project uses the `material_ui` package. Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- If a third-party package breaks because of the old import, use `MaterialUiCompatibilityBridge`, but ask me first.
- Use `GlobalMaterialLocalizations.delegates` from `material_ui` for localization.

### 3.3 Platforms
- Targets: **Android and iOS**. Developing and checking layouts on Chrome or macOS is allowed, but anything that depends on platform behavior (push, secure storage, keychain) must be verified on Android or iOS.
- Do not change macOS, web, Windows, or Linux platform config to make something work there.

## 4. Architecture
Feature-first structure:

```
lib/
  core/            # theme, router, l10n, config, firebase startup, shared widgets, utils, errors
  features/
    auth/
    care_space/    # care recipient + family invites
    home/
    medications/
    family_tasks/
    appointments/
    documents/     # health records + appointment documents
    notifications/
    dads_view/
    profile/
      data/          # repository implementations, Firebase access, DTOs
      domain/        # entities, repository interfaces, use cases
      presentation/  # screens, widgets, providers/controllers
functions/         # Cloud Functions (TypeScript), with its own tests
firebase.json  firestore.rules  firestore.indexes.json  storage.rules
firebase-tests/    # security rules tests (emulator)
```

- Dependency direction: `presentation -> domain <- data`.
- No business logic in widgets. Logic lives in providers/controllers and use cases.
- Features must not import each other's `presentation` code. Share through `domain` or `core`.
- Terminology: "care space" in the spec = the `spaces` collection. Use the names in `docs/DATABASE.md` in code.

## 5. Code style
- Run `dart format` and follow the lints in `analysis_options.yaml`. Zero analyzer warnings.
- Use `const` constructors wherever possible.
- Widgets: small, focused, under ~100 lines. Extract widget classes, not helper methods.
- Files: `snake_case.dart`. Classes: `PascalCase`. One main class per file.
- No `dynamic`, no `!` null assertions unless justified in a comment.
- No hardcoded strings, colors, or sizes. Use l10n, the theme, and the tokens.
- No `print`. Use a logger.
- Never edit generated files (`*.g.dart`, `*.freezed.dart`, generated l10n). Run the generator.
- Comments explain *why*, not *what*.
- TypeScript: strict mode, no `any` without a justification, one function per file, pinned dependencies.

## 6. UI rules
- Responsive: bottom navigation on mobile (Home, Medications, Family, Appointments, Profile); sidebar on wide screens (same pages plus Health records).
- Every screen handles **loading, empty, error, and success** states, and shows an offline banner on data pages.
- Arabic/RTL from the start: `EdgeInsetsDirectional`, `AlignmentDirectional`, no hardcoded left/right.
- Accessibility: minimum 48x48 dp tap targets, readable contrast, semantic labels on icons and buttons, status never by color alone.
- **Dad's view:** large text, large buttons, minimal choices, always a confirm step for "I took this".
- Respect text scaling. Never block large system font sizes.
- Design: the images in `docs/design/` and `docs/DESIGN_TOKENS.md` (if they exist) are the visual source of truth. Layout, behavior, routes, and data come from `docs/PAGES.md` and `docs/DATABASE.md`. If a design conflicts with the accessibility or safety rules, stop and ask me.

## 7. Medication and health data safety (critical)
- The app records prescriptions; it **never suggests, calculates, or changes doses**. No dosage advice anywhere.
- Each scheduled dose time is confirmed independently and stored with who confirmed it and when (server time).
- A confirmation must not be accidentally repeatable. Guard double taps in the UI **and** in the function (transaction).
- A dose with no confirmation is **never** treated as taken.
- Show a clear note that medication details must follow a healthcare professional's prescription.
- Never log medication names, documents, emails, or tokens to the console, analytics, or crash reports. Notifications and audit events contain no medical details.
- Only members of the same space may read or write its data. Enforce this in security rules **and** in functions, never only in the UI.
- Every rule needs a test proving that a user outside the space cannot read or write.

## 8. Security and privacy
- No secrets or service-account files in code or Git. Check `.gitignore` before adding any config file.
- Validate all user input (email, password, names, dates) in the app, in rules, and in functions.
- Uploaded documents: only PDF, JPEG, PNG, with a size limit, enforced in Storage rules.
- Development data is fictional and lives only in the emulator and the seed script. Never use real medical data before the security review.

## 9. Data and errors
- Repositories return typed results (success or failure). Do not throw raw exceptions into the UI.
- Map Firebase and function errors to friendly, translated messages. In debug builds only, print the real exception (never secrets).
- Cancel listeners and subscriptions; do not update disposed widgets. Keep the number of live listeners small (they cost reads).
- Dates and times: store `Timestamp` (UTC), display in local time, and keep the recipient's time zone for medication times.

## 10. Testing (required)
- New logic needs unit tests. New screens with key behavior need widget tests.
- Use `mocktail` for mocks. Flutter tests never touch real Firebase.
- Rules tests and function tests run against the emulators (see `docs/DATABASE.md` section 8).
- Before saying a task is done, run and pass:
  ```
  dart format --set-exit-if-changed .
  flutter analyze
  flutter test
  ```
  plus, for backend tasks, the emulator tests for rules and functions.
- If a test fails, fix the cause. Do not delete or weaken tests to make them pass.

## 11. Performance and cost
- `ListView.builder` for long lists. Avoid rebuilding large trees; use `select` with Riverpod.
- Dispose controllers, streams, and timers.
- Paginate and limit queries. Prefer one query over many small reads. Avoid listeners on large collections.
- Cache and size-limit images. Compress before upload.
- Profile in **profile mode** with DevTools, not debug mode.

## 12. Git
- One branch per feature: `feature/<name>`. Small commits with clear messages. Never commit to `main`, never force-push.
- Do not commit generated build output, emulator export data, debug logs, or secrets.


## 13. Bug fixing
- Find and explain the root cause before changing code.
- Write a failing test first, then the smallest fix. No unrelated refactoring.
- Never fix a bug by weakening a test, a security rule, or an analyzer rule.
- Report what you could not verify.

## 14. Things to NEVER do
- Never build features from "Not in v1".
- Never add packages without approval.
- Never change architecture, state management, folder structure, or the data model without approval.
- Never modify files outside the task scope.
- Never hardcode strings, colors, or secrets.
- Never connect to or deploy to a real Firebase project without my explicit approval.
- Never remove tests, rules, or analyzer lints to get a green result.
- Never claim "done" without running format, analyze, tests, and the emulator tests for backend work.
