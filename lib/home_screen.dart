import 'dart:io';
import 'package:flutter/material.dart';

import 'chapter_screen.dart';
import 'models/learning_models.dart';
import 'models/student.dart';
import 'pages/ai_tutor_screen.dart';
import 'pages/quiz_screen.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'services/curriculum_data.dart';
import 'theme/app_theme.dart';
import 'widgets/quest_card.dart';
import 'widgets/section_title.dart';
import 'widgets/subject_progress_card.dart';
import 'widgets/xp_progress_card.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;
        final isHindi = medium == 'Hindi';
        final nextXP = AppData.xpForNextLevel;
        final scienceSubject = CurriculumData.findSubject('science') ??
            CurriculumData.subjects.first;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Greeting
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor:
                          AppColor.primaryPurple.withValues(alpha: 0.15),
                      backgroundImage: student.profileImagePath != null &&
                              student.profileImagePath!.isNotEmpty
                          ? FileImage(File(student.profileImagePath!))
                          : null,
                      child: student.profileImagePath == null ||
                              student.profileImagePath!.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 32,
                              color: AppColor.primaryPurple,
                            )
                          : null,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHindi
                                ? 'नमस्ते, ${student.name}! 👋'
                                : 'Hey, ${student.name}! 👋',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Class ${student.studentClass} • ${student.medium} Medium',
                            style:
                                Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.primaryPurple,
                                    ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.t('ready_to_learn', medium),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: AppStrings.t('ai_tutor', medium),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AiTutorScreen(),
                          ),
                        );
                      },
                      icon: const Icon(
                        Icons.smart_toy_outlined,
                        color: AppColor.primaryPurple,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // XP card
                XPProgressCard(
                  level: student.level,
                  xp: student.xp % nextXP,
                  nextLevelXP: nextXP,
                ),

                const SizedBox(height: 16),

                // Streak & Coins Row
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.local_fire_department,
                                color: AppColor.accentYellow,
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isHindi
                                          ? '${student.streak} दिन'
                                          : '${student.streak} Day Streak',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      isHindi ? 'रोज़ सीखें!' : 'Keep going!',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.monetization_on,
                                color: AppColor.accentYellow,
                                size: 30,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${student.coins}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      isHindi ? 'सिक्के' : 'Coins',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                SectionTitle(
                  title: AppStrings.t('daily_quests', medium),
                ),

                const SizedBox(height: 10),

                ...CurriculumData.dailyMissions.map((mission) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        if (AppData.isMissionCompletedToday(mission) &&
                            !AppData.isMissionClaimedToday(mission)) {
                          AppData.claimDailyMission(mission);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isHindi
                                    ? 'मिशन पूरा! +${mission.xpReward} XP'
                                    : 'Quest claimed! +${mission.xpReward} XP',
                              ),
                            ),
                          );
                        } else {
                          onNavigateTab?.call(
                            mission.id == 'mission_lesson' ? 1 : 2,
                          );
                        }
                      },
                      child: QuestCard(
                        title: mission.title.get(medium),
                        description: mission.description.get(medium),
                        xp: mission.xpReward,
                        icon: mission.icon,
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),

                SectionTitle(
                  title: AppStrings.t('continue_learning', medium),
                ),

                const SizedBox(height: 10),

                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ChapterScreen(subject: scienceSubject),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColor.mint.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.science,
                              color: AppColor.mint,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  scienceSubject.name.get(medium),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  scienceSubject.chapters.first.title
                                      .get(medium),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 26),

                SectionTitle(
                  title: AppStrings.t('subject_progress', medium),
                ),

                const SizedBox(height: 10),

                ...AppData.subjects.map(
                  (subject) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SubjectProgressCard(
                      subjectName: subject['name'] as String,
                      progress: subject['progress'] as double,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Recommended activity
                Card(
                  color: AppColor.primaryPurple,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () {
                      final allQ = List<QuizQuestion>.from(
                        CurriculumData.getAllQuestions(),
                      )..shuffle();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(
                            title: isHindi ? 'त्वरित चुनौती' : 'Quick Challenge',
                            subjectName: isHindi ? 'मिश्रित' : 'Mixed',
                            questions: allQ.take(5).toList(),
                          ),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.auto_awesome,
                            color: Colors.white,
                            size: 36,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppStrings.t('recommended_activity', medium),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  isHindi
                                      ? '5-प्रश्नों की त्वरित चुनौती आज़माएँ!'
                                      : 'Try a quick 5-question challenge!',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
