<div align="center">

# 🕷️ Spidey Tracker

**Find Spider-Man fans near you on a live map.**
Drop a spot, see who's around, and watch it disappear after 4 hours.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Backend-FFCA28?logo=firebase&logoColor=black)
![Mapbox](https://img.shields.io/badge/Mapbox-Maps-000000?logo=mapbox&logoColor=white)
![Riverpod](https://img.shields.io/badge/State-Riverpod-0553B1)
![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Screenshots](#screenshots)
- [Features](#features)
- [How It Works](#how-it-works)
- [Tech Stack](#tech-stack)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Data Model](#data-model)
- [Privacy & Security](#privacy--security)
- [Disclaimer](#disclaimer)

---

## Overview

Spidey Tracker is a lightweight, anonymous app for Spider-Man fans. Open it, tap once to share your approximate location, and instantly see other fans nearby. No sign-up, no profiles. Every spot expires automatically after 4 hours.

---

## Screenshots

| Splash | Map | Spot Details |
|:---:|:---:|:---:|
| <img src="docs/screenshots/splash.png" width="220"/> | <img src="docs/screenshots/map.png" width="220"/> | <img src="docs/screenshots/spot.png" width="220"/> |

---

## Features

| Feature | Description |
|---|---|
| **One-tap spotting** | Share your location instantly, rounded to ~1 km for privacy |
| **Live map** | See all active fans on a dark-themed Mapbox map in real time |
| **Optional selfie** | Attach a photo to your spot |
| **Auto-expiry** | Spots are removed after 4 hours |
| **Fully anonymous** | No account or personal details required |
| **Pixel-art UI** | Retro arcade style with the *Press Start 2P* font |

---

## How It Works

### Architecture

```mermaid
flowchart LR
    subgraph APP["Flutter App"]
        direction TB
        UI["UI<br/>Screens & Widgets"] --> PR["Riverpod<br/>Providers"]
        PR --> REPO["Repositories"]
        PR --> SVC["Services<br/>Auth · Location · Storage"]
    end

    UI --> MAP["Mapbox<br/>Maps SDK"]
    REPO --> FS[("Cloud Firestore<br/>spots")]
    SVC --> AUTH["Firebase Auth<br/>Anonymous"]
    SVC --> STG[("Firebase Storage<br/>photos")]
```

### Spot Lifecycle

```mermaid
sequenceDiagram
    actor User
    participant App
    participant Firebase

    User->>App: Tap "Spot Me"
    App->>App: Get GPS and round to ~1 km
    App->>Firebase: Sign in anonymously
    opt Selfie attached
        App->>Firebase: Upload photo (max 5 MB)
    end
    App->>Firebase: Create spot (expiresAt = now + 4h)
    Firebase-->>App: Real-time update to all users
    Note over Firebase: Spot is removed after 4 hours
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Framework | Flutter 3.x |
| Maps | Mapbox Maps Flutter |
| Backend | Firebase Auth, Cloud Firestore, Firebase Storage |
| State Management | Riverpod |
| Animation | flutter_animate |
| Typography | Press Start 2P (Google Fonts) |

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x
- [Firebase CLI](https://firebase.google.com/docs/cli) and a Firebase project
- A [Mapbox](https://account.mapbox.com/) account with a public access token

### 1. Clone and install

```bash
git clone https://github.com/<your-username>/spidey-tracker.git
cd spidey-tracker
flutter pub get
```

### 2. Configure environment variables

Create a `.env` file in the project root:

```env
MAPBOX_PUBLIC_TOKEN=your_mapbox_public_token
FIREBASE_API_KEY=your_api_key
FIREBASE_APP_ID=your_app_id
FIREBASE_MESSAGING_SENDER_ID=your_sender_id
FIREBASE_PROJECT_ID=your_project_id
FIREBASE_STORAGE_BUCKET=your_project_id.appspot.com
```

> **Note:** `.env` should be listed in `.gitignore`. Never commit real keys.

### 3. Add the Mapbox token to Android

In `android/app/src/main/AndroidManifest.xml`, replace `YOUR_MAPBOX_PUBLIC_TOKEN_HERE` with your token.

### 4. Add the font

Download [Press Start 2P](https://fonts.google.com/specimen/Press+Start+2P) and place it at:

```
assets/fonts/PressStart2P-Regular.ttf
```

### 5. Connect Firebase

```bash
dart pub global activate flutterfire_cli
flutterfire configure --project=<your-project-id>
firebase deploy --only firestore:rules,storage
```

### 6. Run

```bash
flutter run
```

---

## Project Structure

```
lib/
├── main.dart                  # App entry point
├── firebase_options.dart      # Firebase configuration
├── core/
│   └── constants/             # Colors, strings, env config
├── data/
│   ├── models/                # SpotModel
│   ├── repositories/          # Firestore queries
│   └── services/              # Auth, Location, Storage
├── providers/                 # Riverpod providers & notifiers
└── ui/
    ├── screens/               # SplashScreen, MapScreen
    └── widgets/               # Reusable components
```

---

## Data Model

**Collection:** `spots`

| Field | Type | Description |
|---|---|---|
| `userId` | `string` | Anonymous Firebase UID |
| `nickname` | `string` | Auto-generated, e.g. `SpideyFanABCD` |
| `latitude` | `number` | Rounded to ~1 km |
| `longitude` | `number` | Rounded to ~1 km |
| `imageUrl` | `string?` | Optional selfie URL |
| `city` | `string` | Approximate city name |
| `createdAt` | `timestamp` | Time the spot was created |
| `expiresAt` | `timestamp` | `createdAt` + 4 hours |

---

## Privacy & Security

- **No personal data:** users sign in anonymously
- **Approximate location:** coordinates are rounded to ~1 km before upload
- **Photo limits:** max 5 MB; only the owner can upload or delete
- **Short lifetime:** a 4-hour maximum is enforced server-side

---

## Disclaimer

Spidey Tracker is an unofficial fan project. It is not affiliated with, endorsed by, or sponsored by Marvel, Sony Pictures, or any related entity. Spider-Man and related names are trademarks of their respective owners.
