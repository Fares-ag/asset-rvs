# Firebase setup for AssetFlow Pro (Web)

## 1. Create or use a Firebase project

1. Go to [Firebase Console](https://console.firebase.google.com).
2. Create a new project or select an existing one.

## 2. Add a Web app

1. In Project overview, click the **Web** icon (`</>`).
2. Register the app with a nickname (e.g. "AssetFlow Web").
3. Copy the `firebaseConfig` object from the snippet.

## 3. Update `lib/firebase_options.dart`

1. Open `lib/firebase_options.dart`.
2. Replace the placeholder or existing values with the config from the console:
   - `apiKey`
   - `appId`
   - `messagingSenderId`
   - `projectId`
   - `authDomain`
   - `storageBucket`

Do **not** commit real API keys to public repos; use environment variables or a secure config in production.

## 4. Enable Authentication and Firestore

1. In Firebase Console → **Build** → **Authentication**: enable **Email/Password** sign-in.
2. In **Build** → **Firestore Database**: create a database (start in production mode; we use a `firestore.rules` file in the project).

## 5. Deploy Firestore rules

From the project root:

```bash
firebase use <your-project-id>   # or add .firebaserc
firebase deploy --only firestore
```

Rules are in `firestore.rules`. The first admin must be created manually (see main README).

## 6. Run the app

```bash
flutter pub get
flutter run -d chrome
```

If you see "Web Firebase configuration incomplete", ensure `appId` in `firebase_options.dart` is not `YOUR_WEB_APP_ID` and that all fields match the Firebase Console.
