# HalalScans setup notes

## Local configuration

Copy the templates to ignored local files before running the app or backend:

```powershell
Copy-Item .env.example .env
Copy-Item backend\.env.example backend\.env
```

The Flutter `.env` file is bundled as an app asset, so it must exist before
building or running the app. It contains non-secret settings only. Fill in the
Open Food Facts contact email before making real catalog requests.

| File | Variable | Purpose |
|---|---|---|
| `.env` | `APP_API_BASE_URL` | Backend API base URL. Android emulator development uses `http://10.0.2.2:3000/api/v1`. |
| `.env` | `OPENFOODFACTS_CONTACT_EMAIL` | Contact email included in the Open Food Facts User-Agent. |
| `backend/.env` | `MONGODB_URI` | MongoDB connection string. The requested local MongoDB connection is `mongodb://localhost:27017`; the backend selects the `halalscans` database. |
| `backend/.env` | `PORT` | Backend HTTP port; defaults to `3000` when omitted. |
| `backend/.env` | `FIREBASE_PROJECT_ID` | Firebase project used to verify ID tokens. |
| `backend/.env` | `FIREBASE_SERVICE_ACCOUNT_PATH` | Path to the Firebase Admin service-account JSON, resolved from the backend working directory. Keep the file local and untracked. |

Never put Firebase credentials or other secrets in the app `.env`, source
code, or setup notes. `.env` files and the backend service-account file are
ignored by Git. Keep `google-services.json` in place for the Android Firebase
client configuration.

## Start the backend

Install Node.js 22 or later, start MongoDB locally, configure all four backend
variables, and place the Firebase Admin service-account file at the configured
path. Then run:

```powershell
Set-Location backend
npm install
npm start
```

The API listens on the configured port and provides profile, favorites, scan
history, feedback, pending product submissions, and account-deletion routes.
Private routes require a Firebase ID token and scope records to its verified
user ID. The Android emulator reaches the host backend through
`http://10.0.2.2:3000`; cleartext HTTP is enabled only in the Android debug
manifest. Use HTTPS for a deployed backend.

## Run the app

From the repository root:

```powershell
flutter pub get
flutter run
```

Firebase Android configuration must remain available. On a clean checkout,
create the local app `.env` from the template before running Flutter.

## Verification performed

- Flutter tests: **31 passed**.
- Backend tests: **7 passed**.
- `npm audit --omit=dev`: **0 vulnerabilities**.
- `flutter analyze`: **exited with one warning** for an unused import in the
  unchanged `lib/utils/theme/custom_theme/elevatedButton_theme.dart`; the
  output also reports deprecation and style infos, including some in touched
  files.
- No debug or release APK/AAB build was run.
- Open Food Facts tests use mocked responses. Real barcode and name-search
  requests have not been made because the required contact email is not yet
  configured.
- The backend has not been started against MongoDB or Firebase because the
  Firebase project ID and service-account path still need local configuration.
  Emulator end-to-end behavior has not been verified.

A heuristic scan of 17 Git revisions found no potential secret values. This
does not prove that the entire Git history is free of secrets.

## Manual emulator checklist

- Fresh install shows onboarding once; completing it opens Home as a guest.
- Guest can search by submitting a query, scan a barcode, view product details,
  and see local scan history.
- Search results and history entries open the matching product details; check
  empty, offline, timeout, and rate-limit states.
- Verify unknown products and ingredient concerns are not presented as
  definitively Halal; only explicit product labeling may produce “Labelled
  halal.”
- Guest favorite, feedback, product submission, and profile actions request
  login instead of pretending to save guest account data.
- Complete Firebase phone OTP, provide a required name and optional city for a
  new account, then confirm the protected action continues and guest history
  syncs without duplicate barcodes.
- Existing accounts do not get forced through new-user profile creation.
- Confirm favorites and profile use the signed-in account, then log out and
  verify Firebase sign-out returns to guest Home.
- Verify camera permission denial, camera startup, flashlight, invalid barcode,
  product-not-found, network failure, and retry states on a physical device or
  emulator with camera support.
- Verify small and large screen layouts and Android system navigation.
