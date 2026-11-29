import 'package:flutter/material.dart';

class LocalizedText {
  final String en;
  final String hi;

  const LocalizedText({
    required this.en,
    required this.hi,
  });

  String get(String medium) => medium == 'Hindi' ? hi : en;
}

class LessonSection {
  final LocalizedText heading;
  final LocalizedText body;
  final LocalizedText? example;

  const LessonSection({
    required this.heading,
    required this.body,
    this.example,
  });
}

class QuizQuestion {
  final String id;
  final String subjectId;
  final int minClass;
  final int maxClass;
  final LocalizedText question;
  final List<LocalizedText> options;
  final int correctIndex;
  final LocalizedText explanation;

  const QuizQuestion({
    required this.id,
    required this.subjectId,
    this.minClass = 1,
    this.maxClass = 12,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });
}

class ChapterInfo {
  final String id;
  final String subjectId;
  final int chapterNumber;
  final int minClass;
  final int maxClass;
  final LocalizedText title;
  final LocalizedText summary;
  final int estimatedMinutes;
  final int xpReward;
  final int coinsReward;
  final List<LessonSection> sections;
  final List<LocalizedText> keyTakeaways;
  final List<QuizQuestion> quizQuestions;

  const ChapterInfo({
    required this.id,
    required this.subjectId,
    required this.chapterNumber,
    this.minClass = 1,
    this.maxClass = 12,
    required this.title,
    required this.summary,
    this.estimatedMinutes = 8,
    this.xpReward = 25,
    this.coinsReward = 10,
    required this.sections,
    required this.keyTakeaways,
    required this.quizQuestions,
  });
}

class SubjectInfo {
  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final IconData icon;
  final Color color;
  final List<ChapterInfo> chapters;

  const SubjectInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.chapters,
  });
}

class BadgeInfo {
  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final IconData icon;
  final Color color;

  const BadgeInfo({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

class DailyMission {
  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final int targetCount;
  final int xpReward;
  final int coinsReward;
  final IconData icon;

  const DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.targetCount,
    required this.xpReward,
    required this.coinsReward,
    required this.icon,
  });
}

class RewardItem {
  final String id;
  final LocalizedText title;
  final LocalizedText description;
  final int costCoins;
  final IconData icon;
  final Color color;

  const RewardItem({
    required this.id,
    required this.title,
    required this.description,
    required this.costCoins,
    required this.icon,
    required this.color,
  });
}

class LeaderboardEntry {
  final String name;
  final int studentClass;
  final int xp;
  final int level;
  final bool isCurrentUser;

  const LeaderboardEntry({
    required this.name,
    required this.studentClass,
    required this.xp,
    required this.level,
    this.isCurrentUser = false,
  });
}
