# AssetFlow Pro

Inventory and asset tracking app with QR codes, alerts, and admin controls. Built with Flutter and Firebase.

## Features

- **Auth**: Email/password sign-in and sign-up, forgot password, email verification banner
- **Items**: Add, edit, and track items with categories, QR codes, and images
- **Scan**: Quick scan from home to open an item by QR code
- **Alerts**: High-priority issues, maintenance, untagged items
- **Admin**: Separate admin app (see below) for Super Admin dashboard, user/role management, create admin
- **Offline**: Firestore persistence on mobile; offline banner when disconnected
- **Onboarding**: First-launch intro; then login/signup

## Setup

### 1. Clone and install

```bash
git clone <repo>
cd inventory_clean
flutter pub get
```

### 2. Firebase

- **Web**: Add a web app in [Firebase Console](https://console.firebase.google.com), then update `lib/firebase_options.dart` with the config. See [WEB_FIREBASE_SETUP.md](WEB_FIREBASE_SETUP.md).
- **Android/iOS**: Add `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) from the Firebase project.

### 3. Firestore rules

Deploy rules so the app can read/write data:

```bash
firebase use <your-project-id>
firebase deploy --only firestore
```

Rules are in `firestore.rules` (users, admins, items, authLogs).

### 4. First admin

Create the first admin before using the admin app:

- **Option A**: In Firebase Console → Firestore, create collection `admins` and add a document with **document ID** = the user’s **Firebase Auth UID**, and `isAdmin: true` (plus optional `email`, `name`).
- **Option B**: Run the admin app (see below), sign in as an existing user who is already an admin, then use **Create Admin Account** in System Settings to add the first admin. The very first admin must be created via Option A or by running the admin app and using Create Admin after one admin exists (chicken-and-egg: create one manually in Console first).

## Monorepo layout

The project is split into a **user app** and a **separate admin app**, with shared code in a package:

| Path | Description |
|------|-------------|
| **Root (this folder)** | **Inventory / user app** – login, dashboard, items, alerts, menu (no admin UI). |
| **`packages/assetflow_core`** | Shared package: Firebase config, models, services (auth, admin, items). Used by the admin app. |
| **`apps/admin_app`** | **Admin-only web app** – admin login, Super Admin dashboard, user/role management, create admin. Intended for **web only** (build and host on a website). |

## Run

**User (inventory) app** (from repo root):

```bash
flutter pub get
flutter run
```

For web: `flutter run -d chrome`

**Admin app** – web only (run locally or build for hosting):

```bash
cd apps/admin_app
flutter pub get
# Run in browser
flutter run -d chrome
```

Use the same Firebase project for both; deploy Firestore rules once from the repo root.

### Build and host the admin app (website)

The admin app is a **Flutter web app**. Build it once, then deploy the output to any static host (Firebase Hosting, Netlify, Vercel, etc.):

```bash
cd apps/admin_app
flutter pub get
flutter build web
```

Output is in **`apps/admin_app/build/web/`**. Deploy that folder:

- **Firebase Hosting**: From repo root, `firebase deploy --only hosting` (after configuring `firebase.json` with `"public": "apps/admin_app/build/web"` for a dedicated admin site), or upload the folder in Firebase Console → Hosting.
- **Netlify / Vercel**: Set the build command to `cd apps/admin_app && flutter build web` and publish directory to `apps/admin_app/build/web`, or drag-and-drop the `build/web` folder.
- **Any static host**: Upload the contents of `build/web/` to your server (ensure the server serves `index.html` for all routes so Flutter web routing works).


## Project structure (user app)

- `lib/screens/` – Login, signup, onboarding, profile, settings, help
- `lib/widgets/` – Main app UI (root, dashboard, items, alerts, menu, item detail, etc.)
- `lib/services/` – Firebase, admin, item, item details, storage
- `lib/providers/` – App state, item provider
- `lib/models/` – Item, issue, history, comment, etc.
- `lib/config/` – App theme

## Design

The app uses a shared theme in `lib/config/app_theme.dart` (colors, gradients, radii, typography). Key flows use gradients and cards with soft shadows for a modern look.
