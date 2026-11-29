import 'package:flutter/material.dart';
import 'models/learning_models.dart';
import 'models/student.dart';
import 'pages/lesson_screen.dart';
import 'pages/quiz_screen.dart';
import 'services/app_data.dart';
import 'theme/app_theme.dart';

class ChapterScreen extends StatelessWidget {
  final SubjectInfo subject;

  const ChapterScreen({
    super.key,
    required this.subject,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;
        final chapters = subject.chapters;

        return Scaffold(
          appBar: AppBar(
            title: Text(subject.name.get(medium)),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: subject.color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            subject.icon,
                            color: subject.color,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                subject.name.get(medium),
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                subject.description.get(medium),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.offline_pin,
                                    size: 16,
                                    color: AppColor.success,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    medium == 'Hindi'
                                        ? 'कक्षा ${student.studentClass} • ऑफ़लाइन उपलब्ध'
                                        : 'Class ${student.studentClass} • Available Offline',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.success,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  medium == 'Hindi' ? 'अध्याय' : 'Chapters',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...chapters.map((chapter) {
                  final isDone =
                      student.completedLessonIds.contains(chapter.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonScreen(
                              subject: subject,
                              chapter: chapter,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: isDone
                                  ? AppColor.success.withValues(alpha: 0.16)
                                  : subject.color.withValues(alpha: 0.16),
                              child: isDone
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: AppColor.success,
                                    )
                                  : Text(
                                      '${chapter.chapterNumber}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: subject.color,
                                      ),
                                    ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    chapter.title.get(medium),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    chapter.summary.get(medium),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      _MetaChip(
                                        label: '${chapter.estimatedMinutes} min',
                                        color: subject.color,
                                      ),
                                      _MetaChip(
                                        label: '+${chapter.xpReward} XP',
                                        color: AppColor.primaryPurple,
                                      ),
                                      _MetaChip(
                                        label: '+${chapter.coinsReward} Coins',
                                        color: AppColor.accentYellow,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    final allChapterQuestions = chapters
                        .expand((c) => c.quizQuestions)
                        .toList();
                    if (allChapterQuestions.isEmpty) return;
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => QuizScreen(
                          title:
                              '${subject.name.get(medium)} ${medium == 'Hindi' ? 'अभ्यास परीक्षण' : 'Practice Test'}',
                          subjectName: subject.name.get(medium),
                          questions: allChapterQuestions,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.quiz),
                  label: Text(
                    medium == 'Hindi'
                        ? 'विषय अभ्यास परीक्षण शुरू करें'
                        : 'Start Subject Practice Test',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: subject.color,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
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

class _MetaChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MetaChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
