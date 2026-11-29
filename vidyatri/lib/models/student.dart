class QuizAttempt {
  final String id;
  final String quizTitle;
  final String subject;
  final int score;
  final int totalQuestions;
  final int xpEarned;
  final int coinsEarned;
  final DateTime timestamp;

  const QuizAttempt({
    required this.id,
    required this.quizTitle,
    required this.subject,
    required this.score,
    required this.totalQuestions,
    required this.xpEarned,
    required this.coinsEarned,
    required this.timestamp,
  });

  double get accuracy => totalQuestions == 0 ? 0 : score / totalQuestions;

  Map<String, dynamic> toJson() => {
        'id': id,
        'quizTitle': quizTitle,
        'subject': subject,
        'score': score,
        'totalQuestions': totalQuestions,
        'xpEarned': xpEarned,
        'coinsEarned': coinsEarned,
        'timestamp': timestamp.toIso8601String(),
      };

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      id: json['id'] as String? ?? '',
      quizTitle: json['quizTitle'] as String? ?? 'Quiz',
      subject: json['subject'] as String? ?? 'General',
      score: json['score'] as int? ?? 0,
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      xpEarned: json['xpEarned'] as int? ?? 0,
      coinsEarned: json['coinsEarned'] as int? ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class Student {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final int studentClass;
  final String medium;
  final int level;
  final int xp;
  final int coins;
  final int streak;
  final int completedChapters;
  final int completedQuizzes;
  final String? profileImagePath;
  final List<String> completedLessonIds;
  final List<String> unlockedBadges;
  final List<String> claimedMissionIds;
  final List<String> purchasedRewardIds;
  final List<QuizAttempt> quizHistory;
  final String? lastActiveDate;
  final DateTime? updatedAt;

  const Student({
    this.id = 'local_student',
    required this.name,
    this.email = '',
    this.phoneNumber = '',
    required this.studentClass,
    required this.medium,
    required this.level,
    required this.xp,
    this.coins = 0,
    required this.streak,
    required this.completedChapters,
    required this.completedQuizzes,
    this.profileImagePath,
    this.completedLessonIds = const [],
    this.unlockedBadges = const [],
    this.claimedMissionIds = const [],
    this.purchasedRewardIds = const [],
    this.quizHistory = const [],
    this.lastActiveDate,
    this.updatedAt,
  });

  Student copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    int? studentClass,
    String? medium,
    int? level,
    int? xp,
    int? coins,
    int? streak,
    int? completedChapters,
    int? completedQuizzes,
    String? profileImagePath,
    List<String>? completedLessonIds,
    List<String>? unlockedBadges,
    List<String>? claimedMissionIds,
    List<String>? purchasedRewardIds,
    List<QuizAttempt>? quizHistory,
    String? lastActiveDate,
    DateTime? updatedAt,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      studentClass: studentClass ?? this.studentClass,
      medium: medium ?? this.medium,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      coins: coins ?? this.coins,
      streak: streak ?? this.streak,
      completedChapters: completedChapters ?? this.completedChapters,
      completedQuizzes: completedQuizzes ?? this.completedQuizzes,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      unlockedBadges: unlockedBadges ?? this.unlockedBadges,
      claimedMissionIds: claimedMissionIds ?? this.claimedMissionIds,
      purchasedRewardIds: purchasedRewardIds ?? this.purchasedRewardIds,
      quizHistory: quizHistory ?? this.quizHistory,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phoneNumber': phoneNumber,
        'studentClass': studentClass,
        'medium': medium,
        'level': level,
        'xp': xp,
        'coins': coins,
        'streak': streak,
        'completedChapters': completedChapters,
        'completedQuizzes': completedQuizzes,
        'profileImagePath': profileImagePath,
        'completedLessonIds': completedLessonIds,
        'unlockedBadges': unlockedBadges,
        'claimedMissionIds': claimedMissionIds,
        'purchasedRewardIds': purchasedRewardIds,
        'quizHistory': quizHistory.map((e) => e.toJson()).toList(),
      'lastActiveDate': lastActiveDate,
      'updatedAt': (updatedAt ?? DateTime.now()).toIso8601String(),
    };

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String? ?? 'local_student',
      name: json['name'] as String? ?? 'User',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      studentClass: json['studentClass'] as int? ?? 6,
      medium: json['medium'] as String? ?? 'English',
      level: json['level'] as int? ?? 1,
      xp: json['xp'] as int? ?? 0,
      coins: json['coins'] as int? ?? 0,
      streak: json['streak'] as int? ?? 0,
      completedChapters: json['completedChapters'] as int? ?? 0,
      completedQuizzes: json['completedQuizzes'] as int? ?? 0,
      profileImagePath: json['profileImagePath'] as String?,
      completedLessonIds:
          List<String>.from(json['completedLessonIds'] as List? ?? []),
      unlockedBadges:
          List<String>.from(json['unlockedBadges'] as List? ?? []),
      claimedMissionIds:
          List<String>.from(json['claimedMissionIds'] as List? ?? []),
      purchasedRewardIds:
          List<String>.from(json['purchasedRewardIds'] as List? ?? []),
      quizHistory: (json['quizHistory'] as List? ?? [])
          .map((e) => QuizAttempt.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      lastActiveDate: json['lastActiveDate'] as String?,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? ''),
    );
  }
}
