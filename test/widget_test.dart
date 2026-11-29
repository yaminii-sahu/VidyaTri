import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vidyatri/login_screen.dart';
import 'package:vidyatri/main.dart';
import 'package:vidyatri/models/student.dart';
import 'package:vidyatri/onboarding_screen.dart';
import 'package:vidyatri/pages/ai_tutor_screen.dart';
import 'package:vidyatri/pages/google_signin_page.dart';
import 'package:vidyatri/pages/quiz_screen.dart';
import 'package:vidyatri/services/app_data.dart';
import 'package:vidyatri/services/curriculum_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    AppData.student = const Student(
      name: 'Test Student',
      studentClass: 6,
      medium: 'English',
      level: 1,
      xp: 0,
      coins: 0,
      streak: 0,
      completedChapters: 0,
      completedQuizzes: 0,
    );
    await AppData.init();
  });

  group('Offline Persistence & Gamification Integrity', () {
    test('Student JSON round-trip preserves all fields', () {
      const s = Student(
        name: 'Aarav',
        email: 'aarav@example.com',
        phoneNumber: '9876543210',
        studentClass: 8,
        medium: 'Hindi',
        level: 3,
        xp: 550,
        coins: 45,
        streak: 5,
        completedChapters: 2,
        completedQuizzes: 3,
        completedLessonIds: ['math_ch1', 'sci_ch1'],
        unlockedBadges: ['first_lesson'],
      );
      final decoded = Student.fromJson(s.toJson());
      expect(decoded.name, 'Aarav');
      expect(decoded.studentClass, 8);
      expect(decoded.medium, 'Hindi');
      expect(decoded.xp, 550);
      expect(decoded.coins, 45);
      expect(decoded.completedLessonIds, ['math_ch1', 'sci_ch1']);
    });

    test('completeLesson is idempotent and prevents duplicate XP farming', () {
      final chapter = CurriculumData.subjects.first.chapters.first;
      final firstResult = AppData.completeLesson(chapter);
      final xpAfterFirst = AppData.student.xp;
      final coinsAfterFirst = AppData.student.coins;

      final secondResult = AppData.completeLesson(chapter);

      expect(firstResult, isTrue);
      expect(secondResult, isFalse);
      expect(AppData.student.xp, xpAfterFirst);
      expect(AppData.student.coins, coinsAfterFirst);
      expect(AppData.student.completedChapters, 1);
      expect(AppData.student.unlockedBadges, contains('first_lesson'));
    });

    test('recordQuizAttempt clamps invalid scores and updates history', () {
      final attempt = AppData.recordQuizAttempt(
        quizTitle: 'Math Quick Quiz',
        subject: 'Mathematics',
        score: 99, // Attempted manipulation > totalQuestions
        totalQuestions: 5,
      );
      expect(attempt.score, 5);
      expect(attempt.xpEarned, 65);
      expect(AppData.student.completedQuizzes, 1);
      expect(AppData.student.quizHistory.length, 1);
      expect(AppData.student.unlockedBadges, contains('quiz_starter'));
    });

    test('resolveConflict merges monotonic XP and union of completed lessons', () {
      final local = Student(
        name: 'Local',
        studentClass: 6,
        medium: 'English',
        level: 2,
        xp: 300,
        streak: 2,
        completedChapters: 1,
        completedQuizzes: 1,
        completedLessonIds: const ['math_ch1'],
        updatedAt: DateTime(2026, 1, 2),
      );
      final remote = Student(
        name: 'Remote',
        studentClass: 6,
        medium: 'Hindi',
        level: 2,
        xp: 450,
        streak: 4,
        completedChapters: 1,
        completedQuizzes: 2,
        completedLessonIds: const ['sci_ch1'],
        updatedAt: DateTime(2026, 1, 1),
      );

      final merged = AppData.resolveConflict(local, remote);
      expect(merged.xp, 450);
      expect(merged.completedLessonIds, containsAll(['math_ch1', 'sci_ch1']));
      expect(merged.completedChapters, 2);
      expect(merged.completedQuizzes, 2);
      expect(merged.name, 'Local'); // Newer timestamp wins profile fields
    });

    test('Offline auth registration and OTP verification work', () async {
      await AppData.registerUser(
        name: 'Yamini',
        email: 'yamini@test.com',
        phone: '9876543210',
        password: 'password123',
      );
      final ok = await AppData.authenticateUser(
        emailOrPhone: 'yamini@test.com',
        password: 'password123',
      );
      final bad = await AppData.authenticateUser(
        emailOrPhone: 'yamini@test.com',
        password: 'wrongpassword',
      );
      final otp = AppData.generateOtp();

      expect(ok, isTrue);
      expect(bad, isFalse);
      expect(AppData.verifyOtp(otp), isTrue);
      expect(AppData.verifyOtp('000'), isFalse);
    });
  });

  group('VidyaTri Widget & Navigation Tests', () {
    testWidgets('LoginScreen renders and validates empty input',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        const VidyaTri(initialScreen: LoginScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ElevatedButton), findsOneWidget);

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();
      expect(
        find.text('Please enter your email or phone number'),
        findsOneWidget,
      );
    });

    testWidgets('OnboardingScreen navigates through slides',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const VidyaTri(initialScreen: OnboardingScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.text("Let's Get Started"), findsWidgets);

      await tester.tap(find.text("Let's Get Started").first);
      await tester.pumpAndSettle();
      expect(find.text("I'm a Student"), findsWidgets);

      await tester.tap(find.text("I'm a Student").first);
      await tester.pumpAndSettle();
      expect(find.text('Continue with Google'), findsWidgets);
    });

    testWidgets('MainNavigation switches between all 5 tabs',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        const VidyaTri(initialScreen: MainNavigation()),
      );
      await tester.pump();

      expect(find.text('Continue Learning'), findsWidgets);
      expect(find.text('Quick Actions'), findsOneWidget);

      await tester.tap(find.text('Learn').first, warnIfMissed: false);
      await tester.pump();
      expect(find.text('Mathematics'), findsWidgets);

      await tester.tap(find.text('Play').first, warnIfMissed: false);
      await tester.pump();
      expect(find.text('Quick Quiz'), findsOneWidget);

      await tester.tap(find.text('Rewards').first, warnIfMissed: false);
      await tester.pump();
      expect(find.text('Reward Shop'), findsOneWidget);

      await tester.tap(find.text('Profile').first, warnIfMissed: false);
      await tester.pump();
      expect(find.text('Edit Profile'), findsOneWidget);
    });

    testWidgets('QuizScreen scores an answer and displays explanation',
        (WidgetTester tester) async {
      final q = CurriculumData.subjects.first.chapters.first.quizQuestions.first;
      await tester.pumpWidget(
        VidyaTri(
          initialScreen: QuizScreen(
            title: 'Test Quiz',
            subjectName: 'Mathematics',
            questions: [q],
          ),
        ),
      );

      expect(find.text(q.question.en), findsOneWidget);
      await tester.tap(find.text(q.options[q.correctIndex].en));
      await tester.pump();

      expect(find.text(q.explanation.en), findsOneWidget);
      await tester.tap(find.text('Finish Quiz'));
      await tester.pump();

      expect(find.text('Quiz Complete!'), findsOneWidget);
    });

    testWidgets('GoogleSignInPage renders Firebase Google Sign-In controls',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const VidyaTri(initialScreen: GoogleSignInPage()),
      );
      expect(find.text('Firebase Google Sign-In'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Switch Google Account'), findsOneWidget);
    });

    testWidgets('AiTutorScreen renders voice input mic, TTS Listen, and answers doubt',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const VidyaTri(initialScreen: AiTutorScreen()),
      );
      expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
      expect(find.text('Listen'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'What is photosynthesis?');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('What is photosynthesis?'), findsOneWidget);
      expect(find.textContaining('Photosynthesis'), findsWidgets);
    });
  });
}
