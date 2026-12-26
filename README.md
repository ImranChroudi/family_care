# FamilyCare

FamilyCare is a Flutter app where a family shares the care of a loved one:
medications, family tasks, appointments, and visit documents, with a simple
view for the person receiving care.

## Local backend (Firebase Emulator Suite)

Local development uses the Firebase Local Emulator Suite with the demo project
`demo-familycare`. No real Firebase project is needed in this phase.

Requirements:

- Node.js 22 for the app, emulators, Cloud Functions, and seed script (`nvm use`
  reads `.nvmrc`, which pins 22)
- Node.js 24.12 or later for the security rules tests
  (`@firebase/rules-unit-testing@6` requires it)
- Java 25 or later for the Firestore and Storage emulators
- Flutter stable

Install dependencies and build the Cloud Functions once:

```sh
npm install
npm --prefix functions install
npm --prefix functions run build
```

Start all emulators (Auth, Firestore, Functions, Storage, and the Emulator UI):

```sh
npx firebase emulators:start
```

| Service | URL |
|---|---|
| Emulator UI | http://127.0.0.1:4000 |
| Auth | http://127.0.0.1:9099 |
| Firestore | http://127.0.0.1:8080 |
| Functions | http://127.0.0.1:5001 |
| Storage | http://127.0.0.1:9199 |

To keep emulator data between runs:

```sh
npx firebase emulators:start --import=./emulator-data --export-on-exit=./emulator-data
```

`emulator-data/` and the emulator logs are ignored by Git.

## Seed data for local testing

The seed script creates fictional Auth users and one fictional care space in
the running emulators. It refuses to run unless both emulator host variables
are set, so it can never reach a real Firebase project.

With the emulators already running in another terminal:

```sh
npm --prefix functions run build
FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 \
FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 \
npm run seed
```

The script is idempotent. It creates three fictional accounts, all with the
password `SeedPassword123!`:

| Account | Role in the fictional space |
|---|---|
| `sara.admin@example.test` | `admin` |
| `omar.caregiver@example.test` | `caregiver` |
| `youssef.recipient@example.test` | `care_recipient` |

The seeded space is `spaces/seed-space-family` ("Family of Youssef"). You can
browse it in the Emulator UI at http://127.0.0.1:4000.

## Tests

Rules tests and function tests need different Node versions, so the root
scripts check the running version and stop with a clear message if it is wrong.
Each script starts its own emulators with `firebase emulators:exec`; stop any
already running `firebase emulators:start` first so the ports are free.

Security rules tests (Firestore and Storage emulators), Node.js 24.12+:

```sh
nvm use 24
npm run test:rules
```

Cloud Functions tests (Auth, Firestore, and Functions emulators), Node.js 22:

```sh
nvm use 22
npm run test:functions
```

`npm run test:functions` builds `functions/` first and runs the tests with
`node --test` against the callable function emulator.

## Run the app

Pass `--dart-define=USE_FIREBASE_EMULATORS=true` in debug builds. The app picks
the right emulator host automatically (`10.0.2.2` on the Android emulator,
`127.0.0.1` on the iOS simulator, Chrome, and macOS).

Chrome:

```sh
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATORS=true
```

Android emulator:

```sh
flutter run -d emulator-5554 --dart-define=USE_FIREBASE_EMULATORS=true
```

iOS simulator:

```sh
flutter run -d ios --dart-define=USE_FIREBASE_EMULATORS=true
```

On a physical phone, point the app at the Mac's LAN IP:

```sh
flutter run --dart-define=USE_FIREBASE_EMULATORS=true \
  --dart-define=FIREBASE_EMULATOR_HOST=192.168.1.10
```

Release builds never connect to emulators. When Firebase is not configured for
the build, the app shows a startup error screen instead of starting.

In debug builds, the Home screen has a temporary **Emulator check** button that
verifies anonymous sign-in, a Firestore write and read, the `ping` Cloud
Function, and a Storage upload against the local emulators.

## Documentation

- [docs/SPEC.md](docs/SPEC.md) - product scope
- [docs/DATABASE.md](docs/DATABASE.md) - database design and security rules
- [docs/DECISIONS.md](docs/DECISIONS.md) - architecture decisions
- [docs/UI_GUIDE.md](docs/UI_GUIDE.md) - design tokens and UI rules
- [docs/TASKS.md](docs/TASKS.md) - build tasks
- [AGENTS.md](AGENTS.md) - project rules
