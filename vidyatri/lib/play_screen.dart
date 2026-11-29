import 'package:flutter/material.dart';
import 'models/learning_models.dart';
import 'models/student.dart';
import 'pages/ai_tutor_screen.dart';
import 'pages/quiz_screen.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'services/curriculum_data.dart';
import 'theme/app_theme.dart';
import 'widgets/responsive_layout.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  void _launchQuiz(
    BuildContext context, {
    required String title,
    required String subjectName,
    required int count,
  }) {
    final questions = List<QuizQuestion>.from(CurriculumData.getAllQuestions())
      ..shuffle();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => QuizScreen(
          title: title,
          subjectName: subjectName,
          questions: questions.take(count).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;
        final isHi = medium == 'Hindi';

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.t('play', medium)} 🎮',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(AppStrings.t('learn_through_quizzes', medium)),
                const SizedBox(height: 24),
                Expanded(
                  child: ResponsiveLayout.isCompact(context)
                      ? ListView(
                          children: [
                            _GameCard(
                              title: isHi ? 'त्वरित क्विज़' : 'Quick Quiz',
                              description: isHi
                                  ? '5 प्रश्नों का उत्तर दें'
                                  : 'Answer 5 questions',
                              icon: Icons.quiz,
                              xp: '+30 XP',
                              color: AppColor.primaryPurple,
                              onTap: () => _launchQuiz(
                                context,
                                title: isHi ? 'त्वरित क्विज़' : 'Quick Quiz',
                                subjectName: isHi ? 'मिश्रित' : 'Mixed',
                                count: 5,
                              ),
                            ),
                            _GameCard(
                              title: isHi ? 'दैनिक चुनौती' : 'Daily Challenge',
                              description: isHi
                                  ? 'आज का विशेष ज्ञान परीक्षण'
                                  : 'Today’s special knowledge challenge',
                              icon: Icons.flag,
                              xp: '+50 XP',
                              color: AppColor.mint,
                              onTap: () => _launchQuiz(
                                context,
                                title: isHi ? 'दैनिक चुनौती' : 'Daily Challenge',
                                subjectName: isHi ? 'दैनिक' : 'Daily',
                                count: 4,
                              ),
                            ),
                            _GameCard(
                              title: isHi ? 'बॉस बैटल' : 'Boss Battle',
                              description: isHi
                                  ? 'सभी विषयों की कठिन चुनौती'
                                  : 'Take on an all-subject mastery test',
                              icon: Icons.shield,
                              xp: '+100 XP',
                              color: AppColor.accentYellow,
                              onTap: () => _launchQuiz(
                                context,
                                title: isHi ? 'बॉस बैटल' : 'Boss Battle',
                                subjectName: isHi ? 'सभी विषय' : 'All Subjects',
                                count: CurriculumData.getAllQuestions().length,
                              ),
                            ),
                            _GameCard(
                              title: isHi ? 'AI शंका समाधान' : 'AI Doubt Solver',
                              description: isHi
                                  ? 'अपने प्रश्न पूछें और अभ्यास क्विज़ बनाएं'
                                  : 'Ask doubts & generate practice quizzes',
                              icon: Icons.smart_toy,
                              xp: isHi ? 'AI ट्यूटर' : 'AI Tutor',
                              color: AppColor.success,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AiTutorScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      : GridView.count(
                          crossAxisCount: ResponsiveLayout.isExpanded(context) ? 3 : 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.8,
                          children: [
                            _GameCard(
                              title: isHi ? 'त्वरित क्विज़' : 'Quick Quiz',
                              description: isHi
                                  ? '5 प्रश्नों का उत्तर दें'
                                  : 'Answer 5 questions',
                              icon: Icons.quiz,
                              xp: '+30 XP',
                              color: AppColor.primaryPurple,
                              onTap: () => _launchQuiz(
                                context,
                                title: isHi ? 'त्वरित क्विज़' : 'Quick Quiz',
                                subjectName: isHi ? 'मिश्रित' : 'Mixed',
                                count: 5,
                              ),
                            ),
                            _GameCard(
                              title: isHi ? 'दैनिक चुनौती' : 'Daily Challenge',
                              description: isHi
                                  ? 'आज का विशेष ज्ञान परीक्षण'
                                  : 'Today’s special knowledge challenge',
                              icon: Icons.flag,
                              xp: '+50 XP',
                              color: AppColor.mint,
                              onTap: () => _launchQuiz(
                                context,
                                title: isHi ? 'दैनिक चुनौती' : 'Daily Challenge',
                                subjectName: isHi ? 'दैनिक' : 'Daily',
                                count: 4,
                              ),
                            ),
                            _GameCard(
                              title: isHi ? 'बॉस बैटल' : 'Boss Battle',
                              description: isHi
                                  ? 'सभी विषयों की कठिन चुनौती'
                                  : 'Take on an all-subject mastery test',
                              icon: Icons.shield,
                              xp: '+100 XP',
                              color: AppColor.accentYellow,
                              onTap: () => _launchQuiz(
                                context,
                                title: isHi ? 'बॉस बैटल' : 'Boss Battle',
                                subjectName: isHi ? 'सभी विषय' : 'All Subjects',
                                count: CurriculumData.getAllQuestions().length,
                              ),
                            ),
                            _GameCard(
                              title: isHi ? 'AI शंका समाधान' : 'AI Doubt Solver',
                              description: isHi
                                  ? 'अपने प्रश्न पूछें और अभ्यास क्विज़ बनाएं'
                                  : 'Ask doubts & generate practice quizzes',
                              icon: Icons.smart_toy,
                              xp: isHi ? 'AI ट्यूटर' : 'AI Tutor',
                              color: AppColor.success,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const AiTutorScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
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

class _GameCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final String xp;
  final Color color;
  final VoidCallback onTap;

  const _GameCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.xp,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        onTap: onTap,
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(description),
        ),
        trailing: Text(
          xp,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }
}
