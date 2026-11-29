import 'package:flutter/material.dart';

import 'chapter_screen.dart';
import 'models/learning_models.dart';
import 'models/student.dart';
import 'pages/ai_tutor_screen.dart';
import 'services/app_data.dart';
import 'services/curriculum_data.dart';
import 'widgets/responsive_layout.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int>? onNavigateTab;

  const HomeScreen({super.key, this.onNavigateTab});

  static const Color _navy = Color(0xFF10213C);
  static const Color _textPrimary = Color(0xFF172B55);
  static const Color _textSecondary = Color(0xFF777986);
  static const Color _yellow = Color(0xFFFFB21A);
  static const Color _lavender = Color(0xFFEDE5FF);
  static const Color _purple = Color(0xFF7A68FF);

  String _formatNumber(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      buf.write(s[i]);
      count++;
      if (count % 3 == 0 && i != 0) buf.write(',');
    }
    return buf.toString().split('').reversed.join();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;
        final isHindi = medium == 'Hindi';
        final subjects = CurriculumData.subjects;
        final primarySubject =
            CurriculumData.findSubject('science') ?? subjects.first;
        final primaryChapter = primarySubject.chapters.first;
        final subjectProgress = AppData.getSubjectProgress(primarySubject.id);
        final displayProgress =
            subjectProgress > 0 ? subjectProgress : 0.60;
        final progressPct = (displayProgress * 100).round();

        final completedGoals =
            (student.completedChapters + student.completedQuizzes).clamp(0, 5);
        final goalsProgress = completedGoals > 0 ? completedGoals / 5.0 : 0.60;
        final goalsPct = (goalsProgress * 100).round();
        final displayGoals = completedGoals > 0 ? completedGoals : 3;

        final width = MediaQuery.of(context).size.width;
        final isTwoColumn = width >= 960;

        return Scaffold(
          backgroundColor: const Color(0xFFF7F8FF),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: ResponsiveLayout.isCompact(context) ? 16 : 28,
                vertical: 14,
              ),
              child: isTwoColumn
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Main Column
                        Expanded(
                          flex: 7,
                          child: _buildMainColumn(
                            context,
                            student: student,
                            medium: medium,
                            isHindi: isHindi,
                            primarySubject: primarySubject,
                            primaryChapter: primaryChapter,
                            progress: displayProgress,
                            progressPct: progressPct,
                            displayGoals: displayGoals,
                            goalsProgress: goalsProgress,
                            goalsPct: goalsPct,
                            subjects: subjects,
                          ),
                        ),
                        const SizedBox(width: 22),
                        // Right Sidebar Panel
                        SizedBox(
                          width: 310,
                          child: _buildRightSidebar(
                            context,
                            student: student,
                            isHindi: isHindi,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildMainColumn(
                          context,
                          student: student,
                          medium: medium,
                          isHindi: isHindi,
                          primarySubject: primarySubject,
                          primaryChapter: primaryChapter,
                          progress: displayProgress,
                          progressPct: progressPct,
                          displayGoals: displayGoals,
                          goalsProgress: goalsProgress,
                          goalsPct: goalsPct,
                          subjects: subjects,
                        ),
                        const SizedBox(height: 22),
                        _buildRightSidebar(
                          context,
                          student: student,
                          isHindi: isHindi,
                        ),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMainColumn(
    BuildContext context, {
    required Student student,
    required String medium,
    required bool isHindi,
    required SubjectInfo primarySubject,
    required ChapterInfo primaryChapter,
    required double progress,
    required int progressPct,
    required int displayGoals,
    required double goalsProgress,
    required int goalsPct,
    required List<SubjectInfo> subjects,
  }) {
    final isCompact = ResponsiveLayout.isCompact(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 4. HERO SECTION
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 20 : 28,
            vertical: isCompact ? 20 : 22,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEDE5FF), Color(0xFFE3D9FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: _purple.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isHindi
                          ? 'नमस्ते, ${student.name}! 👋'
                          : 'Hi, ${student.name}! 👋',
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: isCompact ? 22 : 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isHindi
                          ? 'आज कुछ नया सीखने के लिए तैयार हैं?'
                          : 'Ready to learn something new today?',
                      style: TextStyle(
                        color: _textPrimary.withValues(alpha: 0.78),
                        fontSize: isCompact ? 13.5 : 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ChapterScreen(subject: primarySubject),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _yellow,
                            foregroundColor: _navy,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 22,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isHindi
                                    ? 'सीखना जारी रखें'
                                    : 'Continue Learning',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: _navy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                size: 18,
                                color: _navy,
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AiTutorScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.smart_toy_outlined, size: 18),
                          label: Text(isHindi ? 'AI ट्यूटर' : 'AI Tutor'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: _navy,
                            backgroundColor: Colors.white.withValues(alpha: 0.7),
                            side: BorderSide(
                              color: _purple.withValues(alpha: 0.35),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 13,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(24),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (!isCompact) ...[
                const SizedBox(width: 16),
                Image.asset(
                  'assets/images/student_study.png',
                  height: 165,
                  fit: BoxFit.contain,
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 20),

        // 5. CONTINUE LEARNING & 6. YOUR PROGRESS
        if (isCompact) ...[
          _buildContinueLearningCard(
            context,
            student: student,
            medium: medium,
            primarySubject: primarySubject,
            primaryChapter: primaryChapter,
            progress: progress,
            progressPct: progressPct,
          ),
          const SizedBox(height: 16),
          _buildYourProgressCard(
            displayGoals: displayGoals,
            goalsProgress: goalsProgress,
            goalsPct: goalsPct,
          ),
        ] else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 13,
                  child: _buildContinueLearningCard(
                    context,
                    student: student,
                    medium: medium,
                    primarySubject: primarySubject,
                    primaryChapter: primaryChapter,
                    progress: progress,
                    progressPct: progressPct,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  flex: 9,
                  child: _buildYourProgressCard(
                    displayGoals: displayGoals,
                    goalsProgress: goalsProgress,
                    goalsPct: goalsPct,
                  ),
                ),
              ],
            ),
          ),

        const SizedBox(height: 22),

        // 8. QUICK ACTIONS
        const Text(
          'Quick Actions',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        if (isCompact)
          Column(
            children: [
              _QuickActionCard(
                title: 'Learn',
                subtitle: 'Study subjects & practice',
                icon: Icons.menu_book_rounded,
                iconColor: _purple,
                bgColor: const Color(0xFFF1EDFF),
                onTap: () => onNavigateTab?.call(1),
              ),
              const SizedBox(height: 10),
              _QuickActionCard(
                title: 'Play',
                subtitle: 'Quizzes, challenges & games',
                icon: Icons.sports_esports_rounded,
                iconColor: const Color(0xFFE59500),
                bgColor: const Color(0xFFFFF6DF),
                onTap: () => onNavigateTab?.call(2),
              ),
              const SizedBox(height: 10),
              _QuickActionCard(
                title: 'Rewards',
                subtitle: 'Earn points & unlock rewards',
                icon: Icons.card_giftcard_rounded,
                iconColor: _purple,
                bgColor: const Color(0xFFF1EDFF),
                onTap: () => onNavigateTab?.call(3),
              ),
            ],
          )
        else
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  title: 'Learn',
                  subtitle: 'Study subjects & practice',
                  icon: Icons.menu_book_rounded,
                  iconColor: _purple,
                  bgColor: const Color(0xFFF1EDFF),
                  onTap: () => onNavigateTab?.call(1),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _QuickActionCard(
                  title: 'Play',
                  subtitle: 'Quizzes, challenges & games',
                  icon: Icons.sports_esports_rounded,
                  iconColor: const Color(0xFFE59500),
                  bgColor: const Color(0xFFFFF6DF),
                  onTap: () => onNavigateTab?.call(2),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _QuickActionCard(
                  title: 'Rewards',
                  subtitle: 'Earn points & unlock rewards',
                  icon: Icons.card_giftcard_rounded,
                  iconColor: _purple,
                  bgColor: const Color(0xFFF1EDFF),
                  onTap: () => onNavigateTab?.call(3),
                ),
              ),
            ],
          ),

        const SizedBox(height: 22),

        // 9. RECOMMENDED FOR YOU
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recommended for You',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            InkWell(
              onTap: () => onNavigateTab?.call(1),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'View All',
                    style: TextStyle(
                      color: _textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 15, color: _purple),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isCompact ? 1 : (MediaQuery.of(context).size.width >= 1150 ? 4 : 2),
            crossAxisSpacing: 14,
            mainAxisSpacing: 12,
            mainAxisExtent: 86,
          ),
          itemCount: subjects.length.clamp(0, 4),
          itemBuilder: (context, index) {
            final subj = subjects[index];
            return _RecommendedSubjectCard(
              subject: subj,
              medium: medium,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChapterScreen(subject: subj),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildContinueLearningCard(
    BuildContext context, {
    required Student student,
    required String medium,
    required SubjectInfo primarySubject,
    required ChapterInfo primaryChapter,
    required double progress,
    required int progressPct,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _lavender,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  color: _purple,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Continue Learning',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => onNavigateTab?.call(1),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View All',
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 14, color: _purple),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Subject Thumbnail
              Container(
                width: 86,
                height: 76,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFB8B5FF), Color(0xFF8C7BFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      primarySubject.icon,
                      color: Colors.white.withValues(alpha: 0.92),
                      size: 38,
                    ),
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: _yellow,
                          size: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              // Subject Details & Progress
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      primarySubject.name.get(medium),
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Class ${student.studentClass} • ${primaryChapter.title.get(medium)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: const Color(0xFFECEEF6),
                              valueColor:
                                  const AlwaysStoppedAnimation<Color>(_yellow),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '$progressPct%',
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChapterScreen(subject: primarySubject),
                    ),
                  );
                },
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: _yellow,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: _navy,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildYourProgressCard({
    required int displayGoals,
    required double goalsProgress,
    required int goalsPct,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _whiteCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _lavender,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.bar_chart_rounded,
                  color: _purple,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Progress',
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'This Week',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$displayGoals/5',
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Learning Goals',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 66,
                height: 66,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 66,
                      height: 66,
                      child: CircularProgressIndicator(
                        value: goalsProgress.clamp(0.0, 1.0),
                        strokeWidth: 7,
                        backgroundColor: const Color(0xFFECEEF6),
                        valueColor: const AlwaysStoppedAnimation<Color>(_yellow),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Text(
                      '$goalsPct%',
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRightSidebar(
    BuildContext context, {
    required Student student,
    required bool isHindi,
  }) {
    final quizProgress = student.completedQuizzes.clamp(0, 10);
    final quizRatio = quizProgress / 10.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 7A. DAILY STREAK
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFF8E8), Colors.white],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFF3EAD3)),
            boxShadow: [
              BoxShadow(
                color: _navy.withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBC2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFF7A00),
                  size: 26,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${student.streak} ${student.streak == 1 ? 'Day' : 'Days'} Streak',
                      style: const TextStyle(
                        color: _textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Text(
                      'Keep it up!',
                      style: TextStyle(
                        color: _textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_rounded, color: _navy, size: 18),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 7B. MY POINTS
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFF1EDFF), Color(0xFFEAE3FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: _purple.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE59E),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.monetization_on_rounded,
                  color: Color(0xFFE59500),
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Points',
                    style: TextStyle(
                      color: _textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _formatNumber(student.xp > 0 ? student.xp : student.coins),
                    style: const TextStyle(
                      color: _textPrimary,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 7C. REDEEM REWARDS
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _whiteCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Redeem Rewards',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => onNavigateTab?.call(3),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All',
                          style: TextStyle(
                            color: _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: _purple,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _RedeemTile(
                      icon: Icons.palette_outlined,
                      iconColor: const Color(0xFFE59500),
                      bgColor: const Color(0xFFFFF8E6),
                      title: 'Theme\nUnlock',
                      pts: '500 pts',
                      onTap: () => onNavigateTab?.call(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _RedeemTile(
                      icon: Icons.person_outline_rounded,
                      iconColor: _purple,
                      bgColor: const Color(0xFFF3F0FF),
                      title: 'Avatar\nItems',
                      pts: '750 pts',
                      onTap: () => onNavigateTab?.call(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _RedeemTile(
                      icon: Icons.workspace_premium_outlined,
                      iconColor: const Color(0xFFE59500),
                      bgColor: const Color(0xFFFFF8E6),
                      title: 'Badge\nCollection',
                      pts: '1,000 pts',
                      onTap: () => onNavigateTab?.call(3),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // 7D. ACHIEVEMENTS
        Container(
          padding: const EdgeInsets.all(16),
          decoration: _whiteCardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4D9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      color: _yellow,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Achievements',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => onNavigateTab?.call(3),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'View All',
                          style: TextStyle(
                            color: _textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 3),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: _purple,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F9FE),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFECEEF6)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF4D9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.track_changes_rounded,
                            color: _purple,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quiz Champion',
                                style: TextStyle(
                                  color: _textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                'Complete 10 quizzes',
                                style: TextStyle(
                                  color: _textSecondary,
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '$quizProgress/10',
                          style: const TextStyle(
                            color: _textPrimary,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: quizRatio.clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE7E9F4),
                        valueColor: const AlwaysStoppedAnimation<Color>(_yellow),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  BoxDecoration _whiteCardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFEDF0FA)),
      boxShadow: [
        BoxShadow(
          color: _navy.withValues(alpha: 0.04),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF172B55),
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF777986),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF10213C),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecommendedSubjectCard extends StatelessWidget {
  final SubjectInfo subject;
  final String medium;
  final VoidCallback onTap;

  const _RecommendedSubjectCard({
    required this.subject,
    required this.medium,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFEDF0FA)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10213C).withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: subject.color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(subject.icon, color: subject.color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      subject.name.get(medium),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF172B55),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${subject.chapters.length} Chapters',
                      style: const TextStyle(
                        color: Color(0xFF777986),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: Color(0xFF10213C),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RedeemTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String title;
  final String pts;
  final VoidCallback onTap;

  const _RedeemTile({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.title,
    required this.pts,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bgColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF172B55),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE59E),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  pts,
                  style: const TextStyle(
                    color: Color(0xFF10213C),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
