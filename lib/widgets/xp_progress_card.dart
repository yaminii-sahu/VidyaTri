import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class XPProgressCard extends StatelessWidget {
  final int level;
  final int xp;
  final int nextLevelXP;

  const XPProgressCard({
    super.key,
    required this.level,
    required this.xp,
    required this.nextLevelXP,
  });

  @override
  Widget build(BuildContext context) {
    double progress = xp / nextLevelXP;

    if (progress > 1) {
      progress = 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Level $level',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge,
                ),

                Text(
                  '$xp / $nextLevelXP XP',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColor.primaryPurple,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                backgroundColor:
                    AppColor.primaryPurple.withValues(
                      alpha: 0.15,
                    ),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(
                      AppColor.primaryPurple,
                    ),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              '${nextLevelXP - xp} XP until Level ${level + 1}',
            ),
          ],
        ),
      ),
    );
  }
}