# VidyaTri

**VidyaTri** is an offline-first, gamified, bilingual (English & Hindi) educational Flutter application designed to make learning interactive, accessible, and engaging for students from Classes 1 to 12.

---

## Features

- **Offline-First Architecture**: Full access to lessons, quizzes, progress tracking, and local authentication without an internet connection, backed by `SharedPreferences` and an automatic sync queue with conflict resolution.
- **Core Student Flow**: Animated Splash Screen, 3-slide Onboarding, Login, Sign Up, Forgot Password, 4-digit OTP Verification, Username / Class (1–12) / Medium (English & Hindi) setup, and persistent session management.
- **Interactive Learning Management**:
  - Subject-wise & chapter-wise bilingual curriculum (Mathematics, Science, English, Computer Science).
  - Interactive lesson modules with worked examples, key takeaways, and Voice-Guided Read-Aloud mode with playback speed control.
  - MCQ Quiz Engine (Chapter Quizzes, Subject Practice Tests, Quick Quiz, Daily Challenge, Boss Battle) with instant explanations and verified scoring.
- **Tamper-Resistant Gamification**:
  - XP points, progressive Levels, Coins, Daily Streaks, Daily Missions, Achievement Badges, Reward Shop, and Leaderboard.
  - Idempotent lesson completion and score-clamped quiz rewards prevent duplicate XP farming.
- **Additional Learning Tools**:
  - **VidyaTri AI Tutor**: Offline-capable bilingual doubt solver and on-demand practice quiz generator (ready to connect to a FastAPI/LLM backend if desired).
  - **Parent & Teacher Dashboard**: Subject mastery breakdown, average quiz accuracy, quiz history, and personalized study recommendations.
- **Theming & UI**: Light, Dark, and System theme modes with persisted preferences and responsive Material 3 layouts.

---

## Technology Stack

- **Frontend**: Flutter (Material 3)
- **Language**: Dart (`^3.13.0`)
- **Local Persistence**: `shared_preferences`
- **Connectivity Monitoring**: `internet_connection_checker_plus`
- **Media**: `image_picker`
- **Backend**: Python 3.13 / FastAPI / SQLAlchemy / Pydantic v2 / Alembic
- **Database**: PostgreSQL (Production) / SQLite (Local development)
- **Authentication**: JWT Access & Refresh Tokens, bcrypt password hashing, Role-Based Access Control (Student, Parent, Teacher, Admin)
- **API Documentation**: Interactive Swagger UI (`/docs`) & ReDoc (`/redoc`)

---

## Backend Quick Start

The complete production-ready FastAPI backend is located under `backend/`.

### 1. Setup & Environment
```bash
cd backend
python -m venv venv
# Windows:
venv\Scripts\activate
# Linux/macOS:
source venv/bin/activate

pip install -r requirements.txt
cp .env.example .env
```

### 2. Run Database Migrations
```bash
alembic upgrade head
```

### 3. Start Development Server
```bash
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```
- Interactive API Docs: [http://localhost:8000/docs](http://localhost:8000/docs)
- Health Check: [http://localhost:8000/](http://localhost:8000/)

### 4. Run Backend Tests
```bash
pytest -v
```

---

## Folder Structure

```text
VidyaTri/
├── backend/                              # Complete FastAPI Production Backend
│   ├── app/
│   │   ├── main.py                       # FastAPI application & lifespan seeding
│   │   ├── core/                         # config, database, security, dependencies
│   │   ├── models/                       # SQLAlchemy models (User, LMS, Gamification, Sync)
│   │   ├── schemas/                      # Pydantic v2 request/response schemas
│   │   ├── routers/                      # Modular API endpoints (auth, students, lms, quizzes, sync, ai)
│   │   └── services/                     # Business logic (gamification ledger, sync, seed, AI tutor)
│   ├── migrations/                       # Alembic database migrations
│   ├── tests/                            # Pytest end-to-end API test suite
│   ├── requirements.txt                  # Python dependencies
│   └── README.md                         # Backend detailed documentation
├── vidyatri/
│   ├── lib/
│   │   ├── main.dart                     # App entry, theming & 5-tab MainNavigation
│   │   ├── splash_screen.dart            # Animated splash & session bootstrap
│   │   ├── onboarding_screen.dart        # 3-step onboarding carousel
│   │   ├── login_screen.dart             # Email/phone login
│   │   ├── signup_screen.dart            # Student registration
│   │   ├── forgot_password_screen.dart   # Password reset flow
│   │   ├── home_screen.dart              # Dashboard, XP, streaks, daily quests
│   │   ├── learn_screen.dart             # Subject browser
│   │   ├── chapter_screen.dart           # Chapter list & subject practice test
│   │   ├── play_screen.dart              # Quiz modes & AI Tutor launcher
│   │   ├── services/
│   │   │   ├── api_service.dart          # Backend integration service (JWT, sync, offline fallback)
│   │   │   ├── app_data.dart             # Offline reactive state & conflict resolution
│   │   │   └── curriculum_data.dart      # Bilingual offline curriculum data
│   ├── rewards_screen.dart               # Badges, reward shop, leaderboard & stats
│   ├── profile_screen.dart               # Profile, sync status, settings & logout
│   ├── models/
│   │   ├── student.dart                  # Student & QuizAttempt models
│   │   └── learning_models.dart          # Subject, Chapter, Quiz, Badge, Mission models
│   ├── pages/
│   │   ├── otp_page.dart                 # 4-digit OTP verification
│   │   ├── username_page.dart            # Profile setup (name, class, medium)
│   │   ├── lesson_screen.dart            # Interactive lesson & Read-Aloud mode
│   │   ├── quiz_screen.dart              # MCQ quiz engine
│   │   ├── ai_tutor_screen.dart          # AI Doubt Solver & quiz generator
│   │   └── parent_teacher_dashboard_screen.dart # Analytics & recommendations
│   ├── services/
│   │   ├── app_data.dart                 # Persistence, auth, gamification & sync
│   │   ├── app_strings.dart              # English & Hindi UI localization
│   │   └── curriculum_data.dart          # Bilingual offline curriculum & quizzes
│   ├── theme/
│   │   └── app_theme.dart                # VidyaTri light & dark ThemeData
│   └── widgets/
│       ├── connectivity_banner.dart      # Offline/online banner & auto-sync trigger
│       ├── quest_card.dart
│       ├── section_title.dart
│       ├── subject_progress_card.dart
│       └── xp_progress_card.dart
└── test/
    └── widget_test.dart                  # Unit, persistence & widget navigation tests
```

---

## Installation & Setup

1. **Prerequisites**:
   - Flutter SDK (`3.47.0` or newer)
   - Dart SDK (`3.13.0` or newer)
   - Android Studio / Android SDK (for Android builds)
2. **Clone the repository**:
   ```bash
   git clone https://github.com/yaminii-sahu/VidyaTri.git
   cd VidyaTri/vidyatri
   ```
3. **Install dependencies**:
   ```bash
   flutter pub get
   ```
4. **Run static analysis & tests**:
   ```bash
   flutter analyze
   flutter test
   ```
5. **Run the app**:
   ```bash
   flutter run
   ```
6. **Build Android APK**:
   ```bash
   flutter build apk --release
   ```

---

## Google OAuth 2.0 Setup

VidyaTri uses `google_sign_in` on Flutter and `google-auth` (`POST /api/v1/auth/google`) on FastAPI for cryptographic ID token verification.

1. **Google Cloud Console**:
   - Create or select a Google Cloud project.
   - Configure **OAuth consent screen** (External/Internal), add scopes (`email`, `profile`, `openid`), and add your production domain (e.g., `vidyatri.vercel.app`) to **Authorized domains**.
2. **Web OAuth Client ID**:
   - Create an **OAuth client ID → Web application**.
   - Add **Authorized JavaScript origins**: `http://localhost:8080`, `https://vidyatri.vercel.app`.
   - Set the Client ID in `vidyatri/web/index.html` (`<meta name="google-signin-client_id" content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">`) or pass `--dart-define=GOOGLE_WEB_CLIENT_ID=YOUR_WEB_CLIENT_ID.apps.googleusercontent.com` at build/run time.
3. **Android OAuth Client ID**:
   - Create an **OAuth client ID → Android**.
   - Package name: `com.example.vidyatri` (or your production `applicationId` in `vidyatri/android/app/build.gradle.kts`).
   - Add your debug and release **SHA-1 signing certificate fingerprints** (`keytool -list -v -keystore ...`).
   - Pass your Web Client ID as `--dart-define=GOOGLE_SERVER_CLIENT_ID=...` on Android so `google_sign_in` returns an `idToken`.
4. **Backend Environment (`backend/.env`)**:
   ```env
   GOOGLE_CLIENT_IDS="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com,YOUR_ANDROID_CLIENT_ID.apps.googleusercontent.com"
   ```
   > Never commit `.env` or real OAuth client secrets to Git.

---

## Voice Input & Text-to-Speech (AI Tutor)

- **Packages**: `speech_to_text` (`^7.0.0`) and `flutter_tts` (`^4.2.0`).
- **Android Permissions** (`vidyatri/android/app/src/main/AndroidManifest.xml`):
  - `android.permission.RECORD_AUDIO` and `android.permission.INTERNET`
  - `<queries>` declarations for `android.speech.RecognitionService` and `android.intent.action.TTS_SERVICE`.
- **Supported Languages**: English (`en_IN` / `en-US`) and Hindi (`hi_IN` / `hi-IN`) with automatic fallback if a device lacks a specific TTS voice.

---

## HTTP Rate Limiting (SlowAPI)

The FastAPI backend integrates `slowapi` with safe socket-IP identification (`request.client.host`, ignoring spoofable `X-Forwarded-For` headers) and custom HTTP `429` JSON responses.

Configure in `backend/.env`:
```env
RATE_LIMIT_ENABLED=True
# Use memory:// locally; use Redis for multi-instance production deployments:
RATE_LIMIT_STORAGE_URI="redis://localhost:6379/0"
RATE_LIMIT_AUTH="10/minute"
RATE_LIMIT_AI="20/minute"
RATE_LIMIT_DEFAULT="120/minute"
```

---

## Firebase Authentication Setup (Google Sign-In & Email/Password)

VidyaTri uses **Firebase Authentication** (`firebase_core`, `firebase_auth`, `google_sign_in`) on Flutter and **`firebase-admin`** on FastAPI (`POST /api/v1/auth/firebase`), while keeping **PostgreSQL / SQLite** as the primary educational database.

1. **Firebase Console**:
   - Create/select your Firebase project and enable **Email/Password** and **Google** under **Authentication → Sign-in method**.
   - Under **Authentication → Settings → Authorized domains**, ensure `localhost` and your production domain (e.g. `*.vercel.app`) are listed.
2. **Android**:
   - Register package `com.example.vidyatri` with your debug/release SHA-1 & SHA-256 fingerprints and place `google-services.json` in `vidyatri/android/app/` (never commit credentials if private).
3. **Web**:
   - Build or run with `--dart-define` Firebase Web config:
     ```bash
     flutter run -d chrome \
       --dart-define=FIREBASE_API_KEY="your-api-key" \
       --dart-define=FIREBASE_APP_ID="1:...:web:..." \
       --dart-define=FIREBASE_MESSAGING_SENDER_ID="..." \
       --dart-define=FIREBASE_PROJECT_ID="your-project-id" \
       --dart-define=FIREBASE_AUTH_DOMAIN="your-project-id.firebaseapp.com"
     ```
4. **FastAPI Backend (`backend/.env`)**:
   ```env
   FIREBASE_PROJECT_ID="your-project-id"
   FIREBASE_CREDENTIALS_PATH="path/to/firebase-service-account.json"
   # Or provide raw JSON string for cloud deployments:
   # FIREBASE_CREDENTIALS_JSON='{"type":"service_account",...}'
   ```
   > Never commit `firebase-service-account.json` or `.env` files.

---

## Screenshots

> Add app screenshots here (Home Dashboard, Learn & Chapters, Quiz Engine, Rewards & Leaderboard, Hindi Medium, Dark Mode).

---

## Future Roadmap

- Connect `AppData.syncPendingOperations` to a FastAPI + PostgreSQL cloud backend for multi-device sync.
- Integrate native `flutter_tts` / speech-to-text plugins and an optional Gemini/FastAPI endpoint for live AI tutoring.
- Expand curriculum content for Classes 1–12 across additional regional languages.

---

## Contributing

1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/your-feature`).
3. Run `flutter analyze` and `flutter test` before committing.
4. Open a Pull Request describing your changes.
