import 'package:flutter/material.dart';

import 'models/student.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'services/curriculum_data.dart';
import 'theme/app_theme.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;
        final isHi = medium == 'Hindi';
        final leaderboard = AppData.getLeaderboard();

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppStrings.t('rewards', medium)} 🏆',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                Text(AppStrings.t('your_achievements', medium)),
                const SizedBox(height: 24),

                // XP & Coins Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 40,
                          color: AppColor.accentYellow,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${student.xp} XP',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('Level ${student.level}'),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColor.accentYellow.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.monetization_on,
                                color: AppColor.accentYellow,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${student.coins}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  AppStrings.t('badges', medium),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.25,
                  children: CurriculumData.allBadges.map((badge) {
                    final unlocked = student.unlockedBadges.contains(badge.id);
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              badge.icon,
                              size: 34,
                              color: unlocked ? badge.color : Colors.grey,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              badge.title.get(medium),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: unlocked ? null : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              unlocked
                                  ? (isHi ? 'अनलॉक' : 'Unlocked')
                                  : (isHi ? 'लॉक' : 'Locked'),
                              style: TextStyle(
                                fontSize: 11,
                                color: unlocked ? AppColor.success : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                Text(
                  isHi ? 'इनाम की दुकान' : 'Reward Shop',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                ...CurriculumData.rewardShop.map((item) {
                  final owned = student.purchasedRewardIds.contains(item.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: item.color.withValues(alpha: 0.15),
                        child: Icon(item.icon, color: item.color),
                      ),
                      title: Text(
                        item.title.get(medium),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(item.description.get(medium)),
                      trailing: owned
                          ? Chip(
                              label: Text(isHi ? 'प्राप्त' : 'Owned'),
                              backgroundColor:
                                  AppColor.success.withValues(alpha: 0.15),
                            )
                          : ElevatedButton(
                              onPressed: student.coins >= item.costCoins
                                  ? () {
                                      AppData.purchaseReward(item);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            isHi
                                                ? '${item.title.hi} अनलॉक हो गया!'
                                                : 'Unlocked ${item.title.en}!',
                                          ),
                                        ),
                                      );
                                    }
                                  : null,
                              child: Text('${item.costCoins} 🪙'),
                            ),
                    ),
                  );
                }),

                const SizedBox(height: 24),

                Text(
                  isHi ? 'लीडरबोर्ड' : 'Leaderboard',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: List.generate(leaderboard.length, (i) {
                      final entry = leaderboard[i];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: entry.isCurrentUser
                              ? AppColor.primaryPurple
                              : Colors.grey.withValues(alpha: 0.2),
                          child: Text(
                            '#${i + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: entry.isCurrentUser ? Colors.white : null,
                            ),
                          ),
                        ),
                        title: Text(
                          entry.isCurrentUser
                              ? '${entry.name} (${isHi ? 'आप' : 'You'})'
                              : entry.name,
                          style: TextStyle(
                            fontWeight: entry.isCurrentUser
                                ? FontWeight.bold
                                : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          'Class ${entry.studentClass} • Level ${entry.level}',
                        ),
                        trailing: Text(
                          '${entry.xp} XP',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColor.primaryPurple,
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 24),

                Text(
                  AppStrings.t('learning_stats', medium),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.book),
                        title: Text(AppStrings.t('completed_chapters', medium)),
                        trailing: Text('${student.completedChapters}'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.quiz),
                        title: Text(AppStrings.t('completed_quizzes', medium)),
                        trailing: Text('${student.completedQuizzes}'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.local_fire_department),
                        title: Text(AppStrings.t('current_streak', medium)),
                        trailing: Text('${student.streak} days'),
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
