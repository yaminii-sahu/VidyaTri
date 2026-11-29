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
- **Optional Cloud Backend**: Python / FastAPI (sync endpoint & LLM tutor extension ready)

---

## Folder Structure

```text
vidyatri/
├── lib/
│   ├── main.dart                         # App entry, theming & 5-tab MainNavigation
│   ├── splash_screen.dart                # Animated splash & session bootstrap
│   ├── onboarding_screen.dart            # 3-step onboarding carousel
│   ├── login_screen.dart                 # Email/phone login
│   ├── signup_screen.dart                # Student registration
│   ├── forgot_password_screen.dart       # Password reset flow
│   ├── home_screen.dart                  # Dashboard, XP, streaks, daily quests
│   ├── learn_screen.dart                 # Subject browser
│   ├── chapter_screen.dart               # Chapter list & subject practice test
│   ├── play_screen.dart                  # Quiz modes & AI Tutor launcher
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
