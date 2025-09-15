# Google OAuth Setup Instructions

## Required Credentials

After setting up your Google Cloud project, you'll need to update these files with your real credentials:

### 1. Update web/firebase-config.js
Replace the placeholder values with your real Firebase project credentials:

```javascript
const firebaseConfig = {
  apiKey: "YOUR_FIREBASE_API_KEY",
  authDomain: "your-project-id.firebaseapp.com",
  projectId: "your-project-id",
  storageBucket: "your-project-id.appspot.com",
  messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
  appId: "YOUR_APP_ID"
};
```

### 2. Update lib/main.dart
Replace the Firebase options with your real project details:

```dart
await Firebase.initializeApp(
  options: const FirebaseOptions(
    apiKey: "YOUR_FIREBASE_API_KEY",
    authDomain: "your-project-id.firebaseapp.com",
    projectId: "your-project-id",
    storageBucket: "your-project-id.appspot.com",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
    appId: "YOUR_APP_ID",
  ),
);
```

### 3. Update lib/services/auth_service.dart
Replace the Google Sign-In client ID:

```dart
final GoogleSignIn _googleSignIn = GoogleSignIn(
  clientId: "YOUR_GOOGLE_CLIENT_ID.apps.googleusercontent.com",
  scopes: ['email', 'profile'],
);
```

## Quick Setup Steps

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project
3. Enable Google+ API and Google Identity API
4. Create OAuth 2.0 credentials for web
5. Add authorized origins: http://localhost:8080, http://localhost:8081
6. Copy the Client ID and update the code
7. Create a Firebase project and get the config
8. Update all the placeholder values above

## Testing

After updating the credentials:
1. Run `flutter run -d web-server --web-port 8080`
2. Open http://localhost:8080
3. Click "Continue with Google"
4. You should see the real Google Sign-In popup

