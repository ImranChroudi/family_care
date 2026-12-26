# FamilyCare

FamilyCare is a Flutter app where a family shares the care of a loved one:
medications, family tasks, appointments, and visit documents, with a simple
view for the person receiving care.

## Local backend (Firebase Emulator Suite)

Local development uses the Firebase Local Emulator Suite with the demo project
`demo-familycare`. No real Firebase project is needed in this phase.

Requirements:

- Node.js 22 or later (`nvm use` reads `.nvmrc`)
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
