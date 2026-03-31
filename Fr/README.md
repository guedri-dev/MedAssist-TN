# medassist_tn

Flutter app for MedAssist TN.

## Backend (Spring Boot)

The app is currently wired to these endpoints:

- POST `/api/auth/login`
  - body: `{ "email": "...", "password": "..." }`
  - response: `{ "token": "..." }`
- POST `/api/auth/register`
  - body: `{ "name": "...", "email": "...", "password": "..." }`
  - response: `{ "token": "..." }`

## Flutter architecture

- `lib/src/config`
  - `app_config.dart`: API base URL
- `lib/src/data`
  - `remote/`: HTTP client + APIs
  - `local/`: token storage (`shared_preferences`)
  - `auth/`: repository implementation
- `lib/src/domain`
  - repository interfaces (business contracts)
- `lib/src/presentation`
  - UI pages + controllers (Riverpod)
- `lib/src/app_router.dart`
  - navigation with `go_router` + redirect based on token

## Configure API base URL

Default URL is in `lib/src/config/app_config.dart`:

- Android emulator: `http://10.0.2.2:8080`
- Real device on same network: `http://<YOUR_PC_IP>:8080`
- Web: `http://localhost:8080`

You can override it at build/run time:

- `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`

## Notes

- The registration form does not include `age` because the backend `RegisterRequest` has only `name/email/password`.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
