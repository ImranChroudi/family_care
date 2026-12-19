# FamilyCare

FamilyCare is a Flutter app where a family shares the care of a loved one:
medications, family tasks, appointments, and visit documents, with a simple
view for the person receiving care.

## Local backend (Supabase)

Start local Supabase (Docker must be running):

```sh
npx supabase start
```

Studio is available at http://127.0.0.1:54323 and local emails at
http://127.0.0.1:54324.

## Run the app

Copy `.env.example` to `.env` and pass the values with `--dart-define`:

```sh
flutter run \
  --dart-define=SUPABASE_URL=http://127.0.0.1:54321 \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=<your-local-publishable-key> \
  --dart-define=CLERK_PUBLISHABLE_KEY=<your-clerk-publishable-key>
```

On an Android emulator, use `http://10.0.2.2:54321` for `SUPABASE_URL`.

## Documentation

- [docs/SPEC.md](docs/SPEC.md) - product scope
- [docs/DATABASE.md](docs/DATABASE.md) - database design and RLS
- [docs/UI_GUIDE.md](docs/UI_GUIDE.md) - design tokens and UI rules
- [docs/TASKS.md](docs/TASKS.md) - build tasks
- [AGENTS.md](AGENTS.md) - project rules
