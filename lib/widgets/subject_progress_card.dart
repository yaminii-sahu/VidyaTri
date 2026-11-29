import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SubjectProgressCard extends StatelessWidget {
  final String subjectName;
  final double progress;

  const SubjectProgressCard({
    super.key,
    required this.subjectName,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = (progress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  subjectName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                Text('$percentage%'),
              ],
            ),

            const SizedBox(height: 10),

            LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(10),
              color: AppColor.mint,
              backgroundColor:
                  AppColor.mint.withValues(alpha: 0.15),
            ),
          ],
        ),
      ),
    );
  }
}