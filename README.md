# 💊 PillPing — AI-Powered Medicine Reminder & Restock Management System

> BSCS Final Year Project | Institute of Computing, KUST  
> Maymoonah Bibi · Mehak Saeed · Muneeba Bibi  
> Supervisor: Dr. Muhammad Altaf Khan

---

## 📁 Complete Folder Structure

```
pillping/
├── android/                        ← Android native project (auto-generated)
├── ios/                            ← iOS (not needed for Android-only)
├── assets/
│   ├── images/                     ← App images, logo
│   ├── icons/                      ← Custom icons
│   └── animations/                 ← Lottie animation files (.json)
├── lib/
│   ├── main.dart                   ← App entry point, providers, routing
│   │
│   ├── theme/
│   │   └── app_theme.dart          ← Colors, typography, light/dark themes
│   │
│   ├── routes/
│   │   └── app_routes.dart         ← All named routes (GoRouter)
│   │
│   ├── models/
│   │   ├── medicine.dart           ← Medicine, DoseEvent data models
│   │   └── medicine_provider.dart  ← State management (ChangeNotifier)
│   │
│   ├── widgets/
│   │   └── common_widgets.dart     ← Reusable widgets (cards, badges, etc.)
│   │
│   ├── screens/
│   │   ├── auth/
│   │   │   ├── splash_screen.dart      ← Animated splash with floating pills
│   │   │   ├── login_screen.dart       ← Phone + Email login (bilingual)
│   │   │   └── signup_screen.dart      ← Registration with role selection
│   │   │
│   │   ├── home/
│   │   │   ├── main_shell.dart         ← Bottom navigation bar shell
│   │   │   └── home_screen.dart        ← Today's medicines + adherence
│   │   │
│   │   ├── medicine/
│   │   │   ├── add_medicine_screen.dart   ← Add/edit medicine form
│   │   │   └── dose_history_screen.dart   ← (re-exported from settings)
│   │   │
│   │   ├── stock/
│   │   │   └── stock_screen.dart          ← Medicine stock + forecast
│   │   │
│   │   ├── assistant/
│   │   │   └── assistant_screen.dart      ← AI chatbot interface
│   │   │
│   │   ├── caregiver/
│   │   │   └── caregiver_screen.dart      ← Care Circle monitoring
│   │   │
│   │   ├── ar/
│   │   │   └── ar_scan_screen.dart        ← AR camera scan screen
│   │   │
│   │   └── settings/
│   │       ├── settings_screen.dart           ← App settings
│   │       ├── profile_screen.dart            ← User profile
│   │       └── notification_prefs_screen.dart ← Notif prefs + dose history
│   │
│   └── (next phase — backend)
│       ├── services/
│       │   ├── auth_service.dart         ← Firebase Auth
│       │   ├── firestore_service.dart    ← Firestore CRUD
│       │   ├── notification_service.dart ← FCM + local notifications
│       │   ├── sms_service.dart          ← SMS gateway API
│       │   └── ai_service.dart           ← Dialogflow / LLM API calls
│       └── utils/
│           ├── date_utils.dart
│           └── validators.dart
│
├── pubspec.yaml                    ← Dependencies
└── README.md
```

---

## 🚀 Setup Instructions

### 1. Prerequisites
- Flutter SDK 3.x installed → https://flutter.dev/docs/get-started/install
- Android Studio with Android SDK (API 26+)
- Java 17+ (required by Gradle)

### 2. Create the Flutter Project

Open Android Studio → New Flutter Project  
OR from terminal:

```bash
flutter create --org pk.edu.kust --platforms android pillping
cd pillping
```

### 3. Replace/Add Files

Copy all files from this repo into your `lib/` folder, replacing the default `main.dart`.

### 4. Install Dependencies

```bash
flutter pub get
```

### 5. Create Asset Folders

```bash
mkdir -p assets/images assets/icons assets/animations
```

Add a placeholder image to `assets/images/` so Flutter doesn't error on asset declarations.

### 6. Run the App

```bash
# Check connected device
flutter devices

# Run on connected Android device or emulator
flutter run

# Run in debug mode (hot reload enabled)
flutter run --debug
```

---

## 📱 Screens Implemented (Frontend Phase)

| Screen | Status | Description |
|--------|--------|-------------|
| Splash Screen | ✅ | Animated floating pills + logo |
| Login Screen | ✅ | Phone + Email tabs, bilingual |
| Sign Up Screen | ✅ | Role selection (Patient/Caregiver) |
| Home Screen | ✅ | Today's medicines, adherence banner |
| Add Medicine | ✅ | Full form with AR button |
| Stock Screen | ✅ | Progress bars, Urdu labels |
| AI Assistant | ✅ | Chat UI, quick replies, typing indicator |
| Caregiver Monitor | ✅ | Patient cards, missed alerts |
| AR Scan Screen | ✅ | Animated scanner + results |
| Settings | ✅ | SMS toggle, dark mode, language |
| Profile | ✅ | Edit personal info |
| Notification Prefs | ✅ | All notification toggles + snooze slider |
| Dose History | ✅ | Adherence chart + history list |

---

## 🔜 Next Phase: Backend Integration

1. `firebase_core` + `firebase_auth` → replace simulated login
2. `cloud_firestore` → replace `Medicine.samples` with real Firestore reads
3. `firebase_messaging` → connect FCM for real push notifications
4. `http` package → call Dialogflow API from AI Assistant
5. SMS gateway integration (local Pakistani gateway)
6. ARCore / ML Kit for real medicine scanning

---

## 🎨 Design Tokens

| Token | Value | Usage |
|-------|-------|-------|
| `AppColors.primary` | `#1B8A5A` | Buttons, icons, accents |
| `AppColors.bgDark` | `#0D1117` | Dark background |
| `AppColors.bgCard` | `#161B22` | Cards in dark mode |
| `AppColors.danger` | `#E53935` | Low stock, missed doses |
| `AppColors.warning` | `#FFA726` | Caution states |
| Font | Poppins | All UI text |
| Urdu Font | Noto Nastaliq Urdu | All Urdu labels |
