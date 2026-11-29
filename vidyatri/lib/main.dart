import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'learn_screen.dart';
import 'models/student.dart';
import 'play_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'splash_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/connectivity_banner.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      ValueNotifier<ThemeMode>(ThemeMode.system);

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

  @override
  Widget build(BuildContext context) {
    return ConnectivityBanner(
      child: ValueListenableBuilder<Student>(
        valueListenable: AppData.studentNotifier,
        builder: (context, student, _) {
          final medium = student.medium;
          return Scaffold(
            body: IndexedStack(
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
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  selectedIndex = index;
                });
              },
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: AppStrings.t('home', medium),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: AppStrings.t('learn', medium),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.games_outlined),
                  selectedIcon: const Icon(Icons.games),
                  label: AppStrings.t('play', medium),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.emoji_events_outlined),
                  selectedIcon: const Icon(Icons.emoji_events),
                  label: AppStrings.t('rewards', medium),
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  selectedIcon: const Icon(Icons.person),
                  label: AppStrings.t('profile', medium),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
