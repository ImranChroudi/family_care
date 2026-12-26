# Decisions

## 2026-12-25 - Switched from Supabase + Clerk to Firebase

We moved the backend from Supabase + Clerk to Firebase (Auth, Firestore, Cloud Storage,
Cloud Functions) to keep one vendor for authentication, the local Emulator Suite,
security rules, and server logic. Local development uses the demo project
`demo-familycare` on the Firebase Local Emulator Suite only; no real Firebase project is
created yet.
