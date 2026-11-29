import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/app_data.dart';
import '../services/curriculum_data.dart';
import '../theme/app_theme.dart';
import '../widgets/subject_progress_card.dart';

class ParentTeacherDashboardScreen extends StatelessWidget {
  const ParentTeacherDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final isHi = student.medium == 'Hindi';
        final avgAccuracy = student.quizHistory.isEmpty
            ? 0
            : (student.quizHistory
                        .map((e) => e.accuracy)
                        .reduce((a, b) => a + b) /
                    student.quizHistory.length *
                    100)
                .round();

        // Find weakest subject for personalized recommendation
        var weakest = CurriculumData.subjects.first;
        var lowestProgress = 2.0;
        for (final s in CurriculumData.subjects) {
          final p = AppData.getSubjectProgress(s.id);
          if (p < lowestProgress) {
            lowestProgress = p;
            weakest = s;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(
              isHi
                  ? 'अभिभावक / शिक्षक डैशबोर्ड'
                  : 'Parent & Teacher Dashboard',
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          student.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Class ${student.studentClass} • ${student.medium} Medium • Level ${student.level}',
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatPill(
                              label: isHi ? 'कुल XP' : 'Total XP',
                              value: '${student.xp}',
                              color: AppColor.primaryPurple,
                            ),
                            _StatPill(
                              label: isHi ? 'औसत स्कोर' : 'Avg Quiz',
                              value: '$avgAccuracy%',
                              color: AppColor.mint,
                            ),
                            _StatPill(
                              label: isHi ? 'स्ट्रीक' : 'Streak',
                              value: '${student.streak}d',
                              color: AppColor.accentYellow,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isHi ? 'अनुशंसित फोकस' : 'Personalized Recommendation',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                Card(
                  color: AppColor.primaryPurple.withValues(alpha: 0.1),
                  child: ListTile(
                    leading: Icon(weakest.icon, color: weakest.color),
                    title: Text(
                      isHi
                          ? '${weakest.name.get(student.medium)} का अभ्यास करें'
                          : 'Focus on ${weakest.name.get(student.medium)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isHi
                          ? 'इस विषय में सबसे अधिक प्रगति की संभावना है।'
                          : 'Completing the next chapter will boost overall mastery.',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isHi ? 'विषयवार प्रगति' : 'Subject Mastery',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                ...CurriculumData.subjects.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SubjectProgressCard(
                      subjectName: s.name.get(student.medium),
                      progress: AppData.getSubjectProgress(s.id),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isHi ? 'हाल के क्विज़ इतिहास' : 'Recent Quiz History',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (student.quizHistory.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        isHi
                            ? 'अभी तक कोई क्विज़ पूरा नहीं हुआ है।'
                            : 'No quizzes completed yet. Encourage the student to try a Quick Quiz!',
                      ),
                    ),
                  )
                else
                  ...student.quizHistory.take(10).map(
                        (attempt) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.assignment_turned_in,
                              color: AppColor.success,
                            ),
                            title: Text(attempt.quizTitle),
                            subtitle: Text(attempt.subject),
                            trailing: Text(
                              '${attempt.score}/${attempt.totalQuestions}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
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

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatPill({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
