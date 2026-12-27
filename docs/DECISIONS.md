# Decisions

## 2026-12-25 - Switched from Supabase + Clerk to Firebase

We moved the backend from Supabase + Clerk to Firebase (Auth, Firestore, Cloud Storage,
Cloud Functions) to keep one vendor for authentication, the local Emulator Suite,
security rules, and server logic. Local development uses the demo project
`demo-familycare` on the Firebase Local Emulator Suite only; no real Firebase project is
created yet.

## 2026-12-27 - Task 12 documents and health records

- Split Task 12 into 12a (Storage rules for documents, healthRecords rules, health-record
  domain/data/providers, appointment details documents UI, Health records page) and 12b
  (medication photos and platform packages). Photo Storage rules stay default-deny until 12b.
- Approved limits: 10 MB documents, 5 MB medication photos.
- Document category is chosen in the upload dialog (required selector, default Other). One
  health record per uploaded document; default title is the original file name and is
  editable.
- No `getDownloadURL()` for health documents. File bytes are read through the authenticated
  Storage SDK (`getData()` with a max size; `writeToFile()` for a local copy). Images are
  shown from bytes in memory. Temporary files for the system viewer live in the app-private
  temporary directory, are deleted after use, and all temporary files are cleared at sign out.
- Upload order is file first, then health record; if the record write fails the uploaded
  file is deleted. Remove order is record first, then file; a failed file delete is logged
  without file names or personal data.
- Storage rules for `spaces/{spaceId}/files` allow create/delete only (no overwrite/update),
  one Firestore membership lookup per evaluation, admin/caregiver only, allowed content types
  and size limits. Firestore healthRecords updates may only change title, category, notes,
  recordDate and updatedAt; `files` is immutable. `files[].uploadedAt` is a client timestamp
  within 10 minutes of `request.time` and `uploadedByUid == request.auth.uid` (server
  timestamps are unsupported inside arrays); top-level `createdAt` is the server time.
- Known gaps deferred to Task 18: `healthRecord.created` audit event is missing (consider a
  Firestore trigger), orphaned files cleanup (failed file delete or interrupted upload), and
  the known limit that Storage rules only see the client-declared content type, not the
  file bytes.
