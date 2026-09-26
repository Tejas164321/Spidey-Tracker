# 🕷️ Spidey Tracker

> Spot Spider-Man fans near you on an interactive map. Share your location, see nearby Spidey fans, and watch spots vanish after 4 hours!

---

## 📱 Features
- **One-tap spot** — share your approximate location (rounded to ~1km for privacy)
- **Real-time map** — see all active Spidey fans on a dark-navy Mapbox map
- **Photo upload** — add a selfie to your spot (optional)
- **Auto-expiry** — all spots vanish after 4 hours
- **Anonymous** — no account needed, instant access
- **Pixel-art UI** — retro arcade aesthetic matching the official Spider-Man: Brand New Day design

---

## 🚀 Setup

### 1. Clone and install
```bash
flutter pub get
```

### 2. Fill in your API keys
Edit `.env` in the project root:
```
MAPBOX_PUBLIC_TOKEN=pk.eyJ1IjoieW91...
FIREBASE_API_KEY=AIzaSy...
FIREBASE_APP_ID=1:123...
FIREBASE_MESSAGING_SENDER_ID=123456...
FIREBASE_PROJECT_ID=spidey-tracker
FIREBASE_STORAGE_BUCKET=spidey-tracker.appspot.com
```

### 3. Update AndroidManifest
Replace `YOUR_MAPBOX_PUBLIC_TOKEN_HERE` in `android/app/src/main/AndroidManifest.xml` with your Mapbox public token.

### 4. Add Press Start 2P font
Download from [Google Fonts](https://fonts.google.com/specimen/Press+Start+2P) and place:
```
assets/fonts/PressStart2P-Regular.ttf
```

### 5. Firebase setup
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure (replace lib/firebase_options.dart)
flutterfire configure --project=YOUR_PROJECT_ID
```

### 6. Deploy Firestore & Storage rules
```bash
firebase deploy --only firestore:rules,storage
```

### 7. Run
```bash
flutter run
```

---

## 📁 Project Structure
```
lib/
├── main.dart                     # Entry point
├── firebase_options.dart         # Firebase config (from .env)
├── core/constants/               # Colors, strings, env
├── data/
│   ├── models/spot_model.dart    # Spot data class
│   ├── repositories/             # Firestore queries
│   └── services/                 # Auth, Location, Storage
├── providers/                    # Riverpod providers & notifiers
└── ui/
    ├── screens/                  # SplashScreen, MapScreen
    └── widgets/                  # All reusable widgets
```

---

## 🗃️ Firestore Data Model
```json
{
  "spots": {
    "<docId>": {
      "userId": "anon-uid",
      "nickname": "SpideyFanABCD",
      "latitude": 19.07,
      "longitude": 72.87,
      "imageUrl": "https://...",
      "createdAt": "Timestamp",
      "expiresAt": "Timestamp (+4h)",
      "city": "Mumbai"
    }
  }
}
```

---

## 🔒 Security
- Anonymous Firebase Auth — no PII collected
- Coordinates rounded to ~1km precision
- Images: max 5MB, owner-only upload/delete
- Spots: max 4-hour TTL enforced server-side

---

## 🏗️ Tech Stack
| Layer | Tech |
|---|---|
| Framework | Flutter 3.x |
| Maps | Mapbox Maps Flutter |
| Backend | Firebase (Auth + Firestore + Storage) |
| State | Riverpod |
| Fonts | Press Start 2P (Google Fonts) |
| Animation | flutter_animate |

---

*© 2026 Marvel. Spider-Man: Brand New Day.*
