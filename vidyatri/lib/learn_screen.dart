import 'package:flutter/material.dart';
import 'chapter_screen.dart';
import 'models/student.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'services/curriculum_data.dart';
import 'widgets/responsive_layout.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.t('learn', medium)} 📚',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(AppStrings.t('choose_subject', medium)),
                const SizedBox(height: 24),
                Expanded(
                  child: ResponsiveLayout.isCompact(context)
                      ? ListView(
                          children: CurriculumData.subjects.map((subject) {
                            final progress = AppData.getSubjectProgress(subject.id);
                            final pct = (progress * 100).round();
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(12),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChapterScreen(subject: subject),
                                    ),
                                  );
                                },
                                leading: CircleAvatar(
                                  backgroundColor:
                                      subject.color.withValues(alpha: 0.15),
                                  child: Icon(subject.icon, color: subject.color),
                                ),
                                title: Text(
                                  subject.name.get(medium),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  '${subject.chapters.length} ${medium == 'Hindi' ? 'अध्याय' : 'chapters'} • $pct% ${medium == 'Hindi' ? 'पूर्ण' : 'complete'}',
                                ),
                                trailing: const Icon(
                                  Icons.arrow_forward_ios,
                                  size: 18,
                                ),
                              ),
                            );
                          }).toList(),
                        )
                      : GridView.builder(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 400,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 2.8,
                          ),
                          itemCount: CurriculumData.subjects.length,
                          itemBuilder: (context, index) {
                            final subject = CurriculumData.subjects[index];
                            final progress = AppData.getSubjectProgress(subject.id);
                            final pct = (progress * 100).round();
                            return Card(
                              margin: EdgeInsets.zero,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChapterScreen(subject: subject),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 26,
                                        backgroundColor:
                                            subject.color.withValues(alpha: 0.15),
                                        child: Icon(subject.icon, color: subject.color, size: 28),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              subject.name.get(medium),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${subject.chapters.length} ${medium == 'Hindi' ? 'अध्याय' : 'chapters'} • $pct% ${medium == 'Hindi' ? 'पूर्ण' : 'complete'}',
                                              style: Theme.of(context).textTheme.bodySmall,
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
                          },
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
