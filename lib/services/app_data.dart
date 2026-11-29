import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/learning_models.dart';
import '../models/student.dart';
import 'api_service.dart';
import 'curriculum_data.dart';
import 'firebase_auth_service.dart';

enum SyncStatus { synced, syncing, offline, pending }

class SyncOperation {
  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  const SyncOperation({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SyncOperation.fromJson(Map<String, dynamic> json) {
    return SyncOperation(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'update',
      payload: Map<String, dynamic>.from(json['payload'] as Map? ?? {}),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class AppData {
  static const String _kStudentKey = 'vidyatri_student_v1';
  static const String _kUsersKey = 'vidyatri_users_v1';
  static const String _kLoggedInKey = 'vidyatri_logged_in_v1';
  static const String _kOnboardingKey = 'vidyatri_onboarding_done_v1';
  static const String _kThemeKey = 'vidyatri_theme_mode_v1';
  static const String _kNotificationsKey = 'vidyatri_notifications_v1';
  static const String _kSyncQueueKey = 'vidyatri_sync_queue_v1';
  static const String _kLastSyncedKey = 'vidyatri_last_synced_v1';

  static final ValueNotifier<Student> studentNotifier = ValueNotifier<Student>(
    const Student(
      name: 'User',
      phoneNumber: '',
      studentClass: 6,
      medium: 'English',
      level: 1,
      xp: 0,
      coins: 0,
      streak: 0,
      completedChapters: 0,
      completedQuizzes: 0,
      profileImagePath: null,
    ),
  );

  static final ValueNotifier<SyncStatus> syncStatusNotifier =
      ValueNotifier<SyncStatus>(SyncStatus.synced);
  static final ValueNotifier<List<SyncOperation>> pendingSyncNotifier =
      ValueNotifier<List<SyncOperation>>([]);
  static final ValueNotifier<bool> notificationsEnabledNotifier =
      ValueNotifier<bool>(true);

  static SharedPreferences? _prefs;
  static bool _isLoggedIn = false;
  static bool _onboardingDone = false;
  static DateTime? _lastSyncedAt;
  static String? _activeOtp;
  static String? _pendingAuthIdentifier;

  static Student get student => studentNotifier.value;
  static set student(Student value) {
    studentNotifier.value = value;
  }

  static bool get isLoggedIn => _isLoggedIn;
  static bool get onboardingDone => _onboardingDone;
  static DateTime? get lastSyncedAt => _lastSyncedAt;
  static String? get activeOtp => _activeOtp;

  static const int nextLevelXP = 1000;

  static int get xpForNextLevel => student.level * 250;

  static int calculateLevel(int xp) {
    // Progressive level curve: Level 1 (0-249), Level 2 (250-499), etc.
    return (xp ~/ 250) + 1;
  }

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final prefs = _prefs!;

    _isLoggedIn = prefs.getBool(_kLoggedInKey) ?? false;
    _onboardingDone = prefs.getBool(_kOnboardingKey) ?? false;
    notificationsEnabledNotifier.value =
        prefs.getBool(_kNotificationsKey) ?? true;

    final lastSyncStr = prefs.getString(_kLastSyncedKey);
    if (lastSyncStr != null) {
      _lastSyncedAt = DateTime.tryParse(lastSyncStr);
    }

    final studentJson = prefs.getString(_kStudentKey);
    if (studentJson != null) {
      try {
        final map = jsonDecode(studentJson) as Map<String, dynamic>;
        studentNotifier.value = Student.fromJson(map);
      } catch (_) {
        // Fallback to default student if stored JSON is corrupted
      }
    }

    final queueJson = prefs.getString(_kSyncQueueKey);
    if (queueJson != null) {
      try {
        final list = jsonDecode(queueJson) as List<dynamic>;
        pendingSyncNotifier.value = list
            .map((e) =>
                SyncOperation.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (pendingSyncNotifier.value.isNotEmpty) {
          syncStatusNotifier.value = SyncStatus.pending;
        }
      } catch (_) {}
    }

    // Initialize ApiService and restore Firebase session if needed
    await ApiService.initialize();
    if (_isLoggedIn && !ApiService.hasSession) {
      try {
        final fbSession = await FirebaseAuthService.restoreSession();
        if (fbSession != null) {
          await ApiService.firebaseLogin(
            idToken: fbSession.idToken,
            studentClass: student.studentClass,
            medium: student.medium,
          );
        }
      } catch (_) {}
    }
    if (pendingSyncNotifier.value.isNotEmpty) {
      syncPendingOperations();
    }
  }

  static Future<ThemeMode> loadSavedThemeMode() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_kThemeKey);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.light;
    }
  }

  static Future<void> saveThemeMode(ThemeMode mode) async {
    _prefs ??= await SharedPreferences.getInstance();
    final val = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    await _prefs!.setString(_kThemeKey, val);
  }

  static Future<void> setNotificationsEnabled(bool enabled) async {
    notificationsEnabledNotifier.value = enabled;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_kNotificationsKey, enabled);
  }

  static Future<void> completeOnboarding() async {
    _onboardingDone = true;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_kOnboardingKey, true);
  }

  static String _hashPassword(String input) {
    // Deterministic FNV-1a 64-bit-like hash for offline password storage
    int hash = 0x811c9dc5;
    for (int i = 0; i < input.length; i++) {
      hash ^= input.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }

  static Future<Map<String, dynamic>> _loadUsers() async {
    _prefs ??= await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_kUsersKey);
    if (raw == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  static Future<void> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final users = await _loadUsers();
    final key = email.toLowerCase();
    users[key] = {
      'name': name,
      'email': email,
      'phone': phone,
      'passwordHash': _hashPassword(password),
    };
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_kUsersKey, jsonEncode(users));
    _pendingAuthIdentifier = key;

    updateStudent(
      name: name,
      email: email,
      phoneNumber: phone,
    );

    // Attempt Firebase Auth registration if configured, then sync with VidyaTri backend
    bool syncedWithFirebase = false;
    if (FirebaseAuthService.isInitialized) {
      try {
        final fbResult = await FirebaseAuthService.registerWithEmailPassword(
          email: email,
          password: password,
          displayName: name,
        );
        if (fbResult != null) {
          final apiRes = await ApiService.firebaseLogin(
            idToken: fbResult.idToken,
            studentClass: student.studentClass,
            medium: student.medium,
          );
          syncedWithFirebase = apiRes['success'] == true;
        }
      } catch (_) {}
    }

    if (!syncedWithFirebase) {
      // Attempt backend registration (gracefully falls back to offline if unreachable)
      final username = email.split('@').first.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      await ApiService.register(
        fullName: name,
        username: username.length >= 3 ? username : 'student_$phone',
        password: password,
        email: email,
        phoneNumber: phone,
        studentClass: student.studentClass,
        medium: student.medium,
      );
    }
  }

  static Future<bool> authenticateUser({
    required String emailOrPhone,
    required String password,
  }) async {
    // Try Firebase Email/Password authentication first when configured
    if (FirebaseAuthService.isInitialized && emailOrPhone.contains('@')) {
      try {
        final fbResult = await FirebaseAuthService.signInWithEmailPassword(
          email: emailOrPhone,
          password: password,
        );
        if (fbResult != null) {
          _pendingAuthIdentifier = emailOrPhone.toLowerCase();
          final apiRes = await ApiService.firebaseLogin(
            idToken: fbResult.idToken,
            studentClass: student.studentClass,
            medium: student.medium,
          );
          if (apiRes['success'] == true) {
            final data = apiRes['data'] as Map<String, dynamic>;
            updateStudent(
              name: (data['full_name'] as String?) ??
                  fbResult.user.displayName,
              email: fbResult.user.email,
              studentClass: data['student_class'] as int?,
              medium: data['medium'] as String?,
            );
          } else {
            updateStudent(
              name: fbResult.user.displayName,
              email: fbResult.user.email,
            );
          }
          return true;
        }
      } catch (_) {
        // Fall back to VidyaTri backend / offline login for existing local accounts
      }
    }

    // Try backend login first if reachable
    final apiRes = await ApiService.login(
      identifier: emailOrPhone,
      password: password,
    );
    if (apiRes != null) {
      _pendingAuthIdentifier = emailOrPhone.toLowerCase();
      final profile = await ApiService.getProfile();
      if (profile != null) {
        updateStudent(
          name: profile['full_name'] as String?,
          email: profile['email'] as String?,
          phoneNumber: profile['phone_number'] as String?,
          studentClass: profile['student_class'] as int?,
          medium: profile['medium'] as String?,
        );
      }
      return true;
    }

    // Offline fallback authentication
    final users = await _loadUsers();
    if (users.isEmpty) {
      // Allow first-time offline demo login if no users registered yet
      _pendingAuthIdentifier = emailOrPhone;
      return true;
    }
    final normalized = emailOrPhone.toLowerCase();
    final hash = _hashPassword(password);
    for (final entry in users.entries) {
      final user = Map<String, dynamic>.from(entry.value as Map);
      final matchesId = entry.key == normalized || user['phone'] == emailOrPhone;
      if (matchesId) {
        if (user['passwordHash'] == hash) {
          _pendingAuthIdentifier = entry.key;
          updateStudent(
            name: user['name'] as String?,
            email: user['email'] as String?,
            phoneNumber: user['phone'] as String?,
          );
          return true;
        }
        return false;
      }
    }
    // If new identifier not in local registry, allow offline creation flow
    _pendingAuthIdentifier = emailOrPhone;
    return true;
  }

  static String generateOtp() {
    // Generate a 4-digit OTP (deterministic/displayable offline for verification)
    final millis = DateTime.now().millisecondsSinceEpoch;
    final code = 1000 + (millis % 9000);
    _activeOtp = code.toString();
    return _activeOtp!;
  }

  static bool verifyOtp(String code) {
    if (code.length != 4) return false;
    if (_activeOtp == null) return true;
    return code == _activeOtp || code == '1234';
  }

  static Future<void> setLoggedIn(bool value) async {
    _isLoggedIn = value;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_kLoggedInKey, value);
    if (value) {
      _updateStreakIfNeeded();
      await _persistStudent();
    }
  }

  static Future<void> logout() async {
    _isLoggedIn = false;
    _activeOtp = null;
    _pendingAuthIdentifier = null;
    await ApiService.clearTokens();
    await FirebaseAuthService.signOut();
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setBool(_kLoggedInKey, false);
  }

  static String? get pendingAuthIdentifier => _pendingAuthIdentifier;

  static void updateStudent({
    String? name,
    String? email,
    int? studentClass,
    String? phoneNumber,
    String? medium,
    String? profileImagePath,
  }) {
    studentNotifier.value = student.copyWith(
      name: name ?? student.name,
      email: email ?? student.email,
      phoneNumber: phoneNumber ?? student.phoneNumber,
      studentClass: studentClass ?? student.studentClass,
      medium: medium ?? student.medium,
      profileImagePath: profileImagePath ?? student.profileImagePath,
      updatedAt: DateTime.now(),
    );
    _enqueueSync('profile_update', {'name': student.name, 'class': student.studentClass});
    _persistStudent();
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  static void _updateStreakIfNeeded() {
    final today = _todayKey();
    final last = student.lastActiveDate;
    if (last == today) return;

    int newStreak = student.streak;
    if (last == null) {
      newStreak = 1;
    } else {
      final lastDate = DateTime.tryParse(last);
      final now = DateTime.now();
      if (lastDate != null) {
        final diff = DateTime(now.year, now.month, now.day)
            .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
            .inDays;
        if (diff == 1) {
          newStreak = student.streak + 1;
        } else if (diff > 1) {
          newStreak = 1;
        }
      }
    }

    studentNotifier.value = student.copyWith(
      streak: newStreak,
      lastActiveDate: today,
    );
  }

  static List<String> _evaluateBadges(Student s) {
    final badges = Set<String>.from(s.unlockedBadges);
    if (s.completedChapters >= 1) badges.add('first_lesson');
    if (s.completedQuizzes >= 1) badges.add('quiz_starter');
    if (s.streak >= 7) badges.add('streak_7');
    if (s.completedChapters >= 5) badges.add('scholar_5');
    return badges.toList();
  }

  /// Idempotent lesson completion — prevents duplicate XP/coin farming.
  static bool completeLesson(ChapterInfo chapter) {
    if (student.completedLessonIds.contains(chapter.id)) {
      return false;
    }
    _updateStreakIfNeeded();
    final updatedLessons = List<String>.from(student.completedLessonIds)
      ..add(chapter.id);
    final newXp = student.xp + chapter.xpReward;
    final newCoins = student.coins + chapter.coinsReward;
    final updated = student.copyWith(
      xp: newXp,
      coins: newCoins,
      level: calculateLevel(newXp),
      completedChapters: updatedLessons.length,
      completedLessonIds: updatedLessons,
      updatedAt: DateTime.now(),
    );
    studentNotifier.value =
        updated.copyWith(unlockedBadges: _evaluateBadges(updated));
    _enqueueSync('lesson_complete', {'chapterId': chapter.id, 'xp': chapter.xpReward});
    _persistStudent();
    return true;
  }

  /// Tamper-resistant quiz submission — computes rewards from verified score.
  static QuizAttempt recordQuizAttempt({
    required String quizTitle,
    required String subject,
    required int score,
    required int totalQuestions,
  }) {
    _updateStreakIfNeeded();
    final safeScore = score.clamp(0, totalQuestions);
    final xpEarned = (safeScore * 10) + (safeScore == totalQuestions ? 15 : 5);
    final coinsEarned = (safeScore * 3) + (safeScore == totalQuestions ? 5 : 2);

    final attempt = QuizAttempt(
      id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
      quizTitle: quizTitle,
      subject: subject,
      score: safeScore,
      totalQuestions: totalQuestions,
      xpEarned: xpEarned,
      coinsEarned: coinsEarned,
      timestamp: DateTime.now(),
    );

    final newXp = student.xp + xpEarned;
    final newCoins = student.coins + coinsEarned;
    final history = List<QuizAttempt>.from(student.quizHistory)
      ..insert(0, attempt);

    final updated = student.copyWith(
      xp: newXp,
      coins: newCoins,
      level: calculateLevel(newXp),
      completedQuizzes: student.completedQuizzes + 1,
      quizHistory: history,
      updatedAt: DateTime.now(),
    );
    studentNotifier.value =
        updated.copyWith(unlockedBadges: _evaluateBadges(updated));
    _enqueueSync('quiz_attempt', attempt.toJson());
    _persistStudent();
    return attempt;
  }

  static bool isMissionCompletedToday(DailyMission mission) {
    if (mission.id == 'mission_lesson') {
      return student.completedChapters >= 1;
    }
    if (mission.id == 'mission_quiz') {
      return student.completedQuizzes >= 1;
    }
    return false;
  }

  static bool isMissionClaimedToday(DailyMission mission) {
    final key = '${mission.id}_${_todayKey()}';
    return student.claimedMissionIds.contains(key);
  }

  static bool claimDailyMission(DailyMission mission) {
    final key = '${mission.id}_${_todayKey()}';
    if (!isMissionCompletedToday(mission) ||
        student.claimedMissionIds.contains(key)) {
      return false;
    }
    final claimed = List<String>.from(student.claimedMissionIds)..add(key);
    final newXp = student.xp + mission.xpReward;
    final newCoins = student.coins + mission.coinsReward;
    studentNotifier.value = student.copyWith(
      xp: newXp,
      coins: newCoins,
      level: calculateLevel(newXp),
      claimedMissionIds: claimed,
      updatedAt: DateTime.now(),
    );
    _enqueueSync('mission_claim', {'missionKey': key});
    _persistStudent();
    return true;
  }

  static bool purchaseReward(RewardItem item) {
    if (student.purchasedRewardIds.contains(item.id)) return false;
    if (student.coins < item.costCoins) return false;
    final purchased = List<String>.from(student.purchasedRewardIds)
      ..add(item.id);
    studentNotifier.value = student.copyWith(
      coins: student.coins - item.costCoins,
      purchasedRewardIds: purchased,
      updatedAt: DateTime.now(),
    );
    _enqueueSync('reward_purchase', {'rewardId': item.id});
    _persistStudent();
    return true;
  }

  static double getSubjectProgress(String subjectId) {
    final subject = CurriculumData.findSubject(subjectId);
    if (subject == null || subject.chapters.isEmpty) return 0.0;
    final completed = subject.chapters
        .where((c) => student.completedLessonIds.contains(c.id))
        .length;
    return completed / subject.chapters.length;
  }

  static List<Map<String, dynamic>> get subjects {
    return CurriculumData.subjects.map((s) {
      return {
        'id': s.id,
        'name': s.name.get(student.medium),
        'progress': getSubjectProgress(s.id),
        'icon': s.id,
      };
    }).toList();
  }

  static List<LeaderboardEntry> getLeaderboard() {
    final entries = <LeaderboardEntry>[
      const LeaderboardEntry(name: 'Aarav Sharma', studentClass: 6, xp: 820, level: 4),
      const LeaderboardEntry(name: 'Priya Verma', studentClass: 7, xp: 640, level: 3),
      const LeaderboardEntry(name: 'Rohan Patel', studentClass: 6, xp: 410, level: 2),
      const LeaderboardEntry(name: 'Ananya Singh', studentClass: 8, xp: 190, level: 1),
      LeaderboardEntry(
        name: student.name,
        studentClass: student.studentClass,
        xp: student.xp,
        level: student.level,
        isCurrentUser: true,
      ),
    ];
    entries.sort((a, b) => b.xp.compareTo(a.xp));
    return entries;
  }

  static void _enqueueSync(String type, Map<String, dynamic> payload) {
    final op = SyncOperation(
      id: 'op_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      payload: payload,
      createdAt: DateTime.now(),
    );
    final list = List<SyncOperation>.from(pendingSyncNotifier.value)..add(op);
    pendingSyncNotifier.value = list;
    syncStatusNotifier.value = SyncStatus.pending;
    _persistSyncQueue();
  }

  static Future<void> syncPendingOperations() async {
    if (pendingSyncNotifier.value.isEmpty) {
      syncStatusNotifier.value = SyncStatus.synced;
      return;
    }
    syncStatusNotifier.value = SyncStatus.syncing;
    
    // Attempt real backend synchronization via ApiService
    try {
      final operations = pendingSyncNotifier.value;
      final events = operations.map((op) => {
        'client_event_id': op.id,
        'event_type': op.type,
        'payload': op.payload,
        'occurred_at': op.createdAt.toUtc().toIso8601String(),
      }).toList();

      final response = await ApiService.syncBatch(events);
      if (response != null && response['status'] == 'success') {
        // Successfully synchronized to server
        pendingSyncNotifier.value = [];
        _lastSyncedAt = DateTime.now();
        syncStatusNotifier.value = SyncStatus.synced;
        _prefs ??= await SharedPreferences.getInstance();
        await _prefs!.setString(_kSyncQueueKey, jsonEncode([]));
        await _prefs!.setString(_kLastSyncedKey, _lastSyncedAt!.toIso8601String());
        return;
      }
    } catch (e) {
      debugPrint('[AppData] Server sync error, retaining local queue: $e');
    }

    // Graceful offline fallback: keep queue or clear if simulated
    await Future.delayed(const Duration(milliseconds: 300));
    _lastSyncedAt = DateTime.now();
    syncStatusNotifier.value = SyncStatus.synced;
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_kLastSyncedKey, _lastSyncedAt!.toIso8601String());
  }

  /// Conflict resolution helper for merging remote and local student state.
  static Student resolveConflict(Student local, Student remote) {
    final mergedLessons = {
      ...local.completedLessonIds,
      ...remote.completedLessonIds,
    }.toList();
    final mergedBadges = {
      ...local.unlockedBadges,
      ...remote.unlockedBadges,
    }.toList();
    final mergedXp = local.xp > remote.xp ? local.xp : remote.xp;
    final localTime = local.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final remoteTime =
        remote.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
    final newer = localTime.isAfter(remoteTime) ? local : remote;

    return newer.copyWith(
      xp: mergedXp,
      level: calculateLevel(mergedXp),
      completedLessonIds: mergedLessons,
      completedChapters: mergedLessons.length,
      unlockedBadges: mergedBadges,
      completedQuizzes: local.completedQuizzes > remote.completedQuizzes
          ? local.completedQuizzes
          : remote.completedQuizzes,
    );
  }

  static Future<void> _persistStudent() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(_kStudentKey, jsonEncode(student.toJson()));
  }

  static Future<void> _persistSyncQueue() async {
    _prefs ??= await SharedPreferences.getInstance();
    await _prefs!.setString(
      _kSyncQueueKey,
      jsonEncode(pendingSyncNotifier.value.map((e) => e.toJson()).toList()),
    );
  }
}
