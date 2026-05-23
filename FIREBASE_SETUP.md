# Firebase Setup Instructions for V4A Push Notifications

## 1. Create Firebase Project

1. Go to https://console.firebase.google.com/
2. Click **Add Project** → name it **ExpenseAI**
3. Disable Google Analytics (optional) → **Create Project**

## 2. Add Android App

1. In Firebase Console → **Project Settings** → **Add App** → Android
2. **Android package name**: `com.expenseai.expense_tracker`
3. **App nickname**: ExpenseAI (optional)
4. Click **Register App**
5. **Download `google-services.json`**
6. Place it at: `android/app/google-services.json`

## 3. Update android/build.gradle

Add to `buildscript > dependencies` block:

```gradle
classpath 'com.google.gms:google-services:4.4.1'
```

Full example:
```gradle
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.1.0'
        classpath 'com.google.gms:google-services:4.4.1'   // ← ADD THIS
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
    }
}
```

## 4. Update android/app/build.gradle

Add at the **bottom** of the file:

```gradle
apply plugin: 'com.google.gms.google-services'
```

## 5. Run flutter pub get

```bash
flutter pub get
```

## 6. Enable Cloud Messaging in Firebase

1. Firebase Console → **Cloud Messaging** tab
2. Ensure it is enabled (it is by default)

## 7. Test Push Notification

From Firebase Console → **Cloud Messaging** → **Send test message**:
- Target: your device's FCM token (logged by `PushNotificationService.getFcmToken()`)

## 8. Notes

- Push notifications will work automatically once `google-services.json` is in place
- The app gracefully skips Firebase init if the file is missing (no crash)
- Background message handler is registered at `_firebaseBackgroundHandler` in `push_notification_service.dart`
