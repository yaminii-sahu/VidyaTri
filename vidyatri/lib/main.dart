import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'chapter_screen.dart';
import 'home_screen.dart';
import 'learn_screen.dart';
import 'models/student.dart';
import 'play_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'services/curriculum_data.dart';
import 'services/firebase_auth_service.dart';
import 'splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/connectivity_banner.dart';
import 'widgets/responsive_layout.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseAuthService.initializeIfConfigured();
  runApp(const VidyaTri());
}

class VidyaTri extends StatelessWidget {
  final Widget? initialScreen;

  const VidyaTri({super.key, this.initialScreen});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppThemeController.themeMode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'VidyaTri',
          theme: AppColor.lightTheme,
          darkTheme: AppColor.darkTheme,
          themeMode: themeMode,
          home: initialScreen ?? const SplashScreen(),
        );
      },
    );
  }
}

/// Global theme controller.
class AppThemeController {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static void setTheme(ThemeMode mode, {bool persist = true}) {
    themeMode.value = mode;
    if (persist) {
      AppData.saveThemeMode(mode);
    }
  }
}

/// MainNavigation controls the five major sections of VidyaTri.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchSubmitted(String query, String medium) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return;

    for (final subject in CurriculumData.subjects) {
      if (subject.name.get(medium).toLowerCase().contains(q) ||
          subject.name.en.toLowerCase().contains(q)) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ChapterScreen(subject: subject)),
        );
        return;
      }
      for (final ch in subject.chapters) {
        if (ch.title.get(medium).toLowerCase().contains(q) ||
            ch.title.en.toLowerCase().contains(q)) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => ChapterScreen(subject: subject)),
          );
          return;
        }
      }
    }

    if (q.contains('quiz') || q.contains('play') || q.contains('game')) {
      setState(() => selectedIndex = 2);
      return;
    }
    if (q.contains('reward') || q.contains('badge') || q.contains('point')) {
      setState(() => selectedIndex = 3);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('No exact match for "$query". Showing all subjects.')),
    );
    setState(() => selectedIndex = 1);
  }

  void _showNotificationsSheet(Student student) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.notifications_active_rounded, color: Color(0xFFFFB21A)),
            SizedBox(width: 10),
            Text('Notifications'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: Color(0xFFFFF4D9),
                child: Icon(Icons.local_fire_department, color: Color(0xFFFFB21A)),
              ),
              title: Text('${student.streak} Day Learning Streak!'),
              subtitle: const Text('Complete a lesson or quiz today to keep it going.'),
            ),
            const Divider(),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Color(0xFFEDE5FF),
                child: Icon(Icons.emoji_events, color: Color(0xFF6C63FF)),
              ),
              title: Text('Daily Quests Available'),
              subtitle: Text('Earn +45 bonus XP by completing today\'s quests.'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConnectivityBanner(
      child: ValueListenableBuilder<Student>(
        valueListenable: AppData.studentNotifier,
        builder: (context, student, _) {
          final medium = student.medium;
          final isWideScreen = !ResponsiveLayout.isCompact(context);
          final isExpanded = ResponsiveLayout.isExpanded(context);

          final navItems = [
            _SidebarNavItem(
              icon: Icons.home_outlined,
              selectedIcon: Icons.home_rounded,
              label: AppStrings.t('home', medium),
            ),
            _SidebarNavItem(
              icon: Icons.menu_book_outlined,
              selectedIcon: Icons.menu_book_rounded,
              label: AppStrings.t('learn', medium),
            ),
            _SidebarNavItem(
              icon: Icons.sports_esports_outlined,
              selectedIcon: Icons.sports_esports_rounded,
              label: AppStrings.t('play', medium),
            ),
            _SidebarNavItem(
              icon: Icons.card_giftcard_outlined,
              selectedIcon: Icons.card_giftcard_rounded,
              label: AppStrings.t('rewards', medium),
            ),
            _SidebarNavItem(
              icon: Icons.person_outline_rounded,
              selectedIcon: Icons.person_rounded,
              label: AppStrings.t('profile', medium),
            ),
          ];

          final content = IndexedStack(
            index: selectedIndex,
            children: [
              HomeScreen(
                onNavigateTab: (index) {
                  setState(() => selectedIndex = index);
                },
              ),
              const LearnScreen(),
              const PlayScreen(),
              const RewardsScreen(),
              const ProfileScreen(),
            ],
          );

          if (isWideScreen) {
            return Scaffold(
              backgroundColor: const Color(0xFFF7F8FF),
              body: Row(
                children: [
                  // Fixed Deep Navy Sidebar
                  _DesktopSidebar(
                    isExpanded: isExpanded,
                    selectedIndex: selectedIndex,
                    items: navItems,
                    onSelect: (index) => setState(() => selectedIndex = index),
                  ),

                  // Main Light Content Area with Top Header
                  Expanded(
                    child: Column(
                      children: [
                        _DesktopTopHeader(
                          title: navItems[selectedIndex].label,
                          searchController: _searchController,
                          onSearchSubmitted: (val) =>
                              _onSearchSubmitted(val, medium),
                          onNotificationsTap: () =>
                              _showNotificationsSheet(student),
                          onProfileTap: () =>
                              setState(() => selectedIndex = 4),
                          student: student,
                        ),
                        Expanded(
                          child: content,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          return Scaffold(
            backgroundColor: const Color(0xFFF7F8FF),
            body: content,
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              destinations: navItems
                  .map(
                    (item) => NavigationDestination(
                      icon: Icon(item.icon),
                      selectedIcon: Icon(item.selectedIcon),
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
          );
        },
      ),
    );
  }
}

class _SidebarNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const _SidebarNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

class _DesktopSidebar extends StatelessWidget {
  final bool isExpanded;
  final int selectedIndex;
  final List<_SidebarNavItem> items;
  final ValueChanged<int> onSelect;

  const _DesktopSidebar({
    required this.isExpanded,
    required this.selectedIndex,
    required this.items,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final sidebarWidth = isExpanded ? 216.0 : 82.0;

    return Container(
      width: sidebarWidth,
      color: const Color(0xFF10213C),
      child: Stack(
        children: [
          // Decorative curved golden lines near bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 150,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SidebarGoldenWavePainter(),
              ),
            ),
          ),

          Column(
            children: [
              const SizedBox(height: 28),
              // VidyaTri Logo & Wordmark
              Padding(
                padding: EdgeInsets.symmetric(horizontal: isExpanded ? 24 : 12),
                child: Column(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Image.asset(
                        'icon.png',
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (isExpanded) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'VidyaTri',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 3),
                      CustomPaint(
                        size: const Size(74, 6),
                        painter: _GoldenCurvePainter(),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Navigation Items
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.symmetric(
                    horizontal: isExpanded ? 16 : 12,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isActive = index == selectedIndex;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => onSelect(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: EdgeInsets.symmetric(
                            horizontal: isExpanded ? 16 : 0,
                            vertical: 13,
                          ),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFFFB21A)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisAlignment: isExpanded
                                ? MainAxisAlignment.start
                                : MainAxisAlignment.center,
                            children: [
                              Icon(
                                isActive ? item.selectedIcon : item.icon,
                                color: isActive
                                    ? const Color(0xFF10213C)
                                    : Colors.white,
                                size: 22,
                              ),
                              if (isExpanded) ...[
                                const SizedBox(width: 14),
                                Text(
                                  item.label,
                                  style: TextStyle(
                                    color: isActive
                                        ? const Color(0xFF10213C)
                                        : Colors.white,
                                    fontSize: 15,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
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
        ],
      ),
    );
  }
}

class _DesktopTopHeader extends StatelessWidget {
  final String title;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;
  final Student student;

  const _DesktopTopHeader({
    required this.title,
    required this.searchController,
    required this.onSearchSubmitted,
    required this.onNotificationsTap,
    required this.onProfileTap,
    required this.student,
  });

  @override
  Widget build(BuildContext context) {
    final hasFileImg = !kIsWeb &&
        student.profileImagePath != null &&
        student.profileImagePath!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(28, 18, 28, 12),
      color: const Color(0xFFF7F8FF),
      child: Row(
        children: [
          // Page Title with golden underline
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF172B55),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 2),
              CustomPaint(
                size: const Size(54, 5),
                painter: _GoldenCurvePainter(),
              ),
            ],
          ),

          const Spacer(),

          // Search Bar
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE3E6F2), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10213C).withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                controller: searchController,
                onSubmitted: onSearchSubmitted,
                style: const TextStyle(
                  color: Color(0xFF172B55),
                  fontSize: 13.5,
                ),
                decoration: InputDecoration(
                  hintText: 'Search subjects, chapters, quizzes...',
                  hintStyle: const TextStyle(
                    color: Color(0xFF777986),
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF172B55),
                    size: 20,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ),

          const SizedBox(width: 14),

          // Notification Bell Button
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onNotificationsTap,
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE3E6F2)),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10213C).withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFF172B55),
                    size: 22,
                  ),
                  Positioned(
                    top: 9,
                    right: 10,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFB21A),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Student Avatar + Dropdown Arrow
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: onProfileTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: const Color(0xFFEDE5FF),
                  backgroundImage: hasFileImg
                      ? FileImage(File(student.profileImagePath!))
                      : null,
                  child: !hasFileImg
                      ? Text(
                          student.name.isNotEmpty
                              ? student.name[0].toUpperCase()
                              : 'V',
                          style: const TextStyle(
                            color: Color(0xFF10213C),
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFF172B55),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoldenCurvePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFB21A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, size.height * 0.35)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 1.1,
        size.width,
        size.height * 0.25,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SidebarGoldenWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 6; i++) {
      final paint = Paint()
        ..color = const Color(0xFFFFB21A).withValues(alpha: 0.28 + i * 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2;

      final offset = i * 11.0;
      final path = Path()
        ..moveTo(0, size.height * 0.35 + offset)
        ..cubicTo(
          size.width * 0.38,
          size.height * 0.15 + offset,
          size.width * 0.68,
          size.height * 0.85 + offset,
          size.width,
          size.height * 0.65 + offset,
        );
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
