

# FamilyCare - AI Rules

Before any task: read docs/SPEC.md.
For database work: read docs/DATABASE.md first.
For screens and widgets: read docs/UI_GUIDE.md first.
Work only on the task I name from docs/TASKS.md. Do not start other tasks.
Supabase runs locally via `npx supabase`. Never run supabase login, link, or db push.
If a rule here conflicts with a request, stop and ask me.

# please dont forget to give me the commit message in the end of adding or modfying any thing 

check you are working at directory /app_medicament

Terminology: "care space" in the spec = the family_spaces table. Use the names in docs/DATABASE.md in code and SQL. 

## 1. Project context
- FamilyCare is a Flutter app where a family shares care of a loved one: medications, tasks, appointments, and visit documents.
- The existing code is a frontend-only prototype with fictional data (El Amrani family). v1 replaces it with real accounts and real data.
- `docs/SPEC.md` is the single source of truth for scope. If a feature is not in it, do not build it.
## 2. How to work (process)
- One task per session. Do not combine features.
- **Plan first:** give a short plan (files to change, steps, risks) and wait for my approval before coding.
- Touch only the files needed for the task. List them in the plan. If you need another file, ask.
- If anything is unclear, ask. Do not guess.
- Never add, remove, or upgrade a package without asking first.
- Never build anything listed under "Not in v1" in the spec, even if it seems helpful.
- Keep changes small and reviewable. If a diff grows beyond one clear purpose, stop and split it.
- When done, summarize: what changed, which files, how to test it, and anything left unfinished.

## 3. Tech stack (fixed)
- Flutter stable, Dart 3, null safety.
- State management: **Riverpod** only (no setState for app state, no other state packages).
- Navigation: **go_router**.
- Models: **freezed + json_serializable**.
- Authentication: **Clerk** (`clerk_flutter`). Database, file storage, and realtime: **Supabase** (`supabase_flutter`).
- Access Clerk and Supabase only inside the `data` layer (and the auth setup in `core`).
- Local settings: shared_preferences. Sensitive values: flutter_secure_storage.

## Material imports
- This project uses the material_ui package. Import `package:material_ui/material_ui.dart`, never `package:flutter/material.dart`.
- If a third-party package (for example clerk_flutter) breaks because it uses the old import, wrap with MaterialUiCompatibilityBridge. Ask me first.
- Use GlobalMaterialLocalizations from material_ui for localization. 

### 3.1 Clerk + Supabase rules (critical)
- Clerk is the **only** auth system. Supabase Auth is not used: never call `supabase.auth.*` (sign-in, sign-up, session). Supabase receives Clerk's session token through the `accessToken` callback in `Supabase.initialize`.
- The `clerk_flutter` package is **beta** and may have breaking changes. Pin the exact version in `pubspec.yaml`, never use `any` or loose ranges, and ask me before upgrading. Wrap Clerk behind our own `AuthRepository` interface in `domain`, so the rest of the app never imports `clerk_flutter`.
- Clerk user IDs are **text** (for example `user_2abc...`), not UUIDs. In SQL use `text` columns for user IDs and read the user from `auth.jwt()->>'sub'`. Never use `auth.uid()` and never create `uuid` user-id columns.
- **Row Level Security (RLS) is mandatory** on every table and storage bucket from the first migration. No table may exist without policies. Access is allowed only for members of the same care space, checked through a `family_memberships` table.
- Policies must use `(select auth.jwt()->>'sub')` so Postgres can cache the value.
- Never put the Supabase `service_role` key in the app, in git, or in any client code. Only the publishable (anon) key is allowed in the app.
- Never trust the client for permissions. Admin-only actions (invite, remove member, delete) must be enforced in RLS or in an Edge Function.
- Care-space membership is stored in our own Supabase tables. Do not use Clerk Organizations unless I approve it.
- All schema changes go through versioned SQL migrations in `supabase/migrations/`. Never change the database by hand or without a migration file, and never edit an old migration after it is applied.
- Storage buckets for documents and medication photos are **private**. Use signed URLs with a short expiry. Allow only PDF and image types with a size limit.
- Invitation emails are sent from a server-side function (Supabase Edge Function), never from the app. An invite must create a pending record that is linked to the user after they sign in with Clerk.
- use the supabase local
- Keep Clerk and Supabase keys in environment config (`--dart-define` or a gitignored env file), never in source code.

## 4. Architecture
Feature-first structure:

```
lib/
  core/            # theme, router, l10n, shared widgets, utils, errors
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
      data/          # repositories impl, data sources, DTOs
      domain/        # entities, repository interfaces, use cases
      presentation/  # screens, widgets, providers/controllers
```

- Backend code lives outside `lib/`: `supabase/migrations/` (SQL schema and RLS policies), `supabase/functions/` (Edge Functions), `supabase/tests/` (policy tests).
- Dependency direction: `presentation -> domain <- data`. Presentation never talks to the backend directly.
- No business logic in widgets. Logic lives in providers/controllers and use cases.
- Features must not import each other's `presentation` code. Share through `domain` or `core`.

## 5. Code style
- Run `dart format` and follow `very_good_analysis` (or `flutter_lints` strict). Zero analyzer warnings.
- Use `const` constructors wherever possible.
- Widgets: small, focused, under ~100 lines. Extract widgets into classes, not helper methods.
- Files: `snake_case.dart`. Classes: `PascalCase`. One main class per file.
- No `dynamic`, no `!` null assertions unless justified in a comment.
- No hardcoded strings, colors, or sizes. Use l10n, `Theme`, and design tokens in `core`.
- No `print`. Use a logger.
- Never edit generated files (`*.g.dart`, `*.freezed.dart`). Run `dart run build_runner build --delete-conflicting-outputs`.
- Comments explain *why*, not *what*.

## 6. UI rules
- Responsive: bottom navigation on mobile (Home, Medications, Family, Appointments, Profile); sidebar on wide screens (same pages plus Health records).
- Every screen handles **loading, empty, error, and success** states.
- Support Arabic/RTL from the start: use `EdgeInsetsDirectional`, `AlignmentDirectional`, and avoid hardcoded left/right.
- Accessibility: minimum 48x48 tap targets, readable contrast, semantic labels on icons and buttons.
- **Dad's view:** large text, large buttons, minimal choices, always a confirm step for "I took this." Keep it very simple.
- Respect text scaling. Never block large system font sizes.

## 7. Medication and health data safety (critical)
- The app records prescriptions; it **never suggests, calculates, or changes doses**. No dosage advice anywhere.
- Each scheduled dose time is confirmed independently and stored with who confirmed it and when.
- A confirmation must not be accidentally repeatable. Guard against double taps and duplicate submissions.
- Show a clear note that medication details must follow a healthcare professional's prescription.
- Never log medication names, health documents, emails, or tokens to the console or analytics.
- Only members of the same care space may read or write its data. Enforce this with Supabase RLS policies (see 3.1), not only in the UI.
- Every RLS policy needs a test (a SQL test or an integration test) proving that a user outside the care space cannot read or write its data.

## 8. Security and privacy
- No secrets, API keys, or passwords in code or in git. Use environment config and `.env` (gitignored).
- Validate all user input (email, password, names, dates) before sending.
- Use secure storage for tokens. Do not store health data unencrypted outside the backend.
- Uploaded documents: allow only PDF/image types and enforce a size limit.
- Prototype fictional data must be removed or isolated in a clearly marked demo mode. Never mix it with real data.

## 9. Data and errors
- Repositories return typed results (success or failure). Do not throw raw exceptions into the UI.
- Map backend errors to friendly, translated messages.
- Backend calls must be cancellable and must not update disposed widgets.
- Dates and times: store in UTC, display in local time. Medication times need clear timezone handling.

## 10. Testing (required)
- New logic needs unit tests. New screens with key behavior need widget tests.
- Use `mocktail` for mocks. Tests must not hit the real backend.
- Write tests for the critical rules: dose confirmation, task complete/reopen, permissions, form validation.
- Before saying a task is done, run and pass:
  ```
  dart format --set-exit-if-changed .
  flutter analyze
  flutter test
  ```
- If a test fails, fix the cause. Do not delete or weaken tests to make them pass.

## 11. Performance
- `ListView.builder` for long lists. Avoid rebuilding large widget trees; use `select` with Riverpod.
- Dispose controllers, streams, and timers.
- Cache and size-limit images (medication photos). Compress before upload.
- Profile in **profile mode** with DevTools, not debug mode.

## 12. Git
- One branch per feature: `feature/<name>`.
- Small commits with clear messages (`feat: add medication dose confirmation`).
- Never commit directly to `main`. Never force-push.
- Do not commit generated build output or secrets.

## 13. Things to NEVER do
- Never build features from "Not in v1."
- Never change architecture, state management, or folder structure without approval.
- Never modify files outside the task scope.
- Never hardcode strings, colors, or secrets.
- Never remove tests or analyzer rules to get a green result.
- Never claim "done" without running format, analyze, and tests.