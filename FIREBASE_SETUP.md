# 🔥 Firebase Setup Guide for PillPing

## Step 1 — Create Firebase Project

1. Go to https://console.firebase.google.com
2. Click **"Add project"**
3. Name it: `PillPing`
4. Disable Google Analytics (not needed now) → **Create project**

---

## Step 2 — Add Android App to Firebase

1. In Firebase console click **"Add app"** → Android icon
2. Fill in:
   - **Package name**: `pk.edu.kust.pillping`
   - **App nickname**: PillPing
   - **Debug signing cert**: leave blank for now
3. Click **Register app**
4. **Download `google-services.json`**
5. Place it in: `android/app/google-services.json`

---

## Step 3 — Update android/build.gradle

Add to the `dependencies` block:
```gradle
classpath 'com.google.gms:google-services:4.4.2'
```

---

## Step 4 — Update android/app/build.gradle

At the very bottom, add:
```gradle
apply plugin: 'com.google.gms.google-services'
```

Also make sure `minSdkVersion` is **21** or higher:
```gradle
defaultConfig {
    minSdkVersion 21
    targetSdkVersion 34
}
```

---

## Step 5 — AndroidManifest.xml Permissions

Open `android/app/src/main/AndroidManifest.xml` and add these inside `<manifest>`:

```xml
<!-- Internet (required for Firebase, AI, SMS) -->
<uses-permission android:name="android.permission.INTERNET"/>

<!-- Camera (for AR scan) -->
<uses-permission android:name="android.permission.CAMERA"/>
<uses-feature android:name="android.hardware.camera" android:required="false"/>

<!-- Microphone (for voice AI assistant) -->
<uses-permission android:name="android.permission.RECORD_AUDIO"/>

<!-- Notifications (Android 13+) -->
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

<!-- Exact alarms (for scheduled dose reminders) -->
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
<uses-permission android:name="android.permission.USE_EXACT_ALARM"/>

<!-- Vibration for alerts -->
<uses-permission android:name="android.permission.VIBRATE"/>

<!-- Keep CPU awake for background reminders -->
<uses-permission android:name="android.permission.WAKE_LOCK"/>

<!-- Boot receiver (reschedule after phone restart) -->
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
```

Also inside `<application>`:
```xml
<!-- FCM notification icon -->
<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@mipmap/ic_launcher"/>

<!-- Boot receiver to reschedule reminders -->
<receiver android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver"
    android:exported="true">
    <intent-filter>
        <action android:name="android.intent.action.BOOT_COMPLETED"/>
    </intent-filter>
</receiver>
```

---

## Step 6 — Enable Firebase Services

In Firebase Console, enable:

### Authentication
- Go to **Authentication → Sign-in method**
- Enable: **Email/Password** ✅
- Enable: **Phone** ✅

### Firestore Database
- Go to **Firestore Database → Create database**
- Start in **test mode** (for development)
- Choose region: `asia-south1` (Mumbai — closest to Pakistan)

### Cloud Messaging (FCM)
- Already enabled by default when you add the app

### Storage (for AR scan logs)
- Go to **Storage → Get started**
- Start in test mode

---

## Step 7 — Firestore Security Rules

In Firebase Console → Firestore → Rules, paste:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can only read/write their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      
      match /medicines/{medicineId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /doseHistory/{eventId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /refillForecasts/{forecastId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /arScanLogs/{logId} {
        allow write: if request.auth != null && request.auth.uid == userId;
      }
    }
    
    // Caregiver links — both patient and caregiver can read
    match /caregiverLinks/{linkId} {
      allow read: if request.auth != null && (
        resource.data.patientUid == request.auth.uid ||
        resource.data.caregiverUid == request.auth.uid
      );
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null && (
        resource.data.patientUid == request.auth.uid ||
        resource.data.caregiverUid == request.auth.uid
      );
    }
  }
}
```

---

## Step 8 — Run flutter pub get

```bash
flutter pub get
```

Then run the app:
```bash
flutter run
```

---

## ⚠️ Important Notes

1. **Never commit `google-services.json` to GitHub** — add it to `.gitignore`
2. **Never hardcode API keys** in Dart files — use environment variables or Firebase Remote Config
3. For the AI assistant API key, create a **Firebase Cloud Function** as a proxy
4. Test on a real Android device for camera/AR features
