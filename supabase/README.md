# Supabase

This directory holds the local configuration for your Supabase project, along with the migrations, functions, and seed data you add over time. Commit it to version control, but leave out local CLI state such as `.temp/` and any file with secrets, like `functions/.env`.

Run `supabase --help` to see what the CLI can do, or read the [local development guide](https://supabase.com/docs/guides/local-development).

[Supabase](https://supabase.com) is an open source Postgres development platform.

## Local workflow

```bash
npx supabase start      # Docker Desktop must be running
npx supabase db reset   # applies migrations, then seed.sql (wipes local data)
npx supabase test db    # pgTAP tests in supabase/tests/database
```

Never run `supabase login`, `supabase link` or `supabase db push` for this project:
it only uses the local stack and fictional data.

## Clerk session token claims required by `create_family_space()`

Auth is Clerk only; Supabase Auth is not used. The signed-in user id is read from
`auth.jwt()->>'sub'`, and `public.users.id` stores that Clerk id as `text`.

`create_family_space(space_name, recipient_name, relationship_label)` creates the
`public.users` profile on first use. Because its signature has no name or email
parameters, it reads them from the Clerk session token. **Task 4 must configure
these custom claims in the Clerk Dashboard** (Sessions -> Customize session token):

```json
{
  "email": "{{user.primary_email_address}}",
  "full_name": "{{user.full_name}}"
}
```

Clerk's default session token does not include them. The Supabase integration
must also add the `role: "authenticated"` claim; Supabase requires it for the
`authenticated` Postgres role. Without `email` and `full_name`, creating a profile
fails with SQLSTATE `22023`; an existing profile is never overwritten.

Reference: <https://clerk.com/docs/guides/sessions/customize-session-tokens>

## Test identities

`supabase/tests/database/*.sql` simulate Clerk tokens with `set local role
authenticated` and `set local request.jwt.claims = '{"sub":"user_test_...","role":"authenticated"}'`.
`anon` gets no table privileges, and every table has RLS enabled.
