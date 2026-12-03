# Express ERP Web — adaptive branch

Base: adaptive_mobile_tablet, commit 2fedb85151b308e7ef1ac7315b559d7a8a0da944,
version 1.2.95+157. This is a browser development preview, not a production
release. Mobile/tablet startup and existing business logic are retained.

## Run

Use a Flutter SDK compatible with the checked-in lockfile (Flutter >=3.44.0,
Dart >=3.13.2). No dependency changes were made.

```sh
flutter pub get
flutter run -d chrome --web-port=8080
flutter test test/web_session_repository_test.dart
flutter build web --release --dart-define=APP_VERSION=1.2.95+157
```

## Browser differences

- Browser startup skips native SQLite, HttpOverrides, orientation and mobile
  notification initialization. In-memory user and company data are cleared on
  reload, requiring a new login. Client-side routing is not an authorization boundary.
- Wide browsers use the existing adaptive tablet dashboard with a dynamic module
  sidebar; narrow browsers keep the existing responsive layout.
- Existing native SSL overrides are retained only on the native path. Browser
  API calls require valid trusted TLS certificates. Fix server certificates;
  never disable browser security.
- Set ORDS CORS headers/preflight for the exact development origin. Use an
  authenticated HTTPS same-origin gateway in production. Remove any embedded
  credentials from browser code, rotate exposed credentials, validate company
  routing and enforce permissions on every server endpoint before deployment.
- Web push, remaining native plugins, file uploads, deep-link restoration and
  module-level testing remain to be completed. Do not publicly deploy or use
  production data until the security and compatibility checks pass.
- Run mobile/tablet regression tests before merging. Build and runtime tests
  have not been executed as part of this commit.
