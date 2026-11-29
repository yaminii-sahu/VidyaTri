import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'login_screen.dart';
import 'main.dart';
import 'models/student.dart';
import 'pages/ai_tutor_screen.dart';
import 'pages/parent_teacher_dashboard_screen.dart';
import 'services/app_data.dart';
import 'services/app_strings.dart';
import 'services/curriculum_data.dart';
import 'theme/app_theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _changeProfilePicture() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Change Profile Picture',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Take Photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Choose from Gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              if (AppData.student.profileImagePath != null &&
                  AppData.student.profileImagePath!.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text('Remove Photo'),
                  onTap: () {
                    AppData.updateStudent(profileImagePath: '');
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );

    if (source == null) return;

    final XFile? image = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (image == null) return;
    AppData.updateStudent(profileImagePath: image.path);
  }

  void _editProfile() {
    final student = AppData.student;
    final nameController = TextEditingController(text: student.name);
    final phoneController = TextEditingController(text: student.phoneNumber);
    String selectedClass =
        (student.studentClass >= 1 && student.studentClass <= 12)
            ? student.studentClass.toString()
            : '6';
    String selectedMedium = student.medium;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Edit Profile',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Name',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedClass,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'Class',
                        prefixIcon: const Icon(Icons.school_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      items: List.generate(
                        12,
                        (i) => DropdownMenuItem(
                          value: '${i + 1}',
                          child: Text('Class ${i + 1}'),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => selectedClass = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Medium',
                        prefixIcon: const Icon(Icons.language),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: RadioGroup<String>(
                        groupValue: selectedMedium,
                        onChanged: (String? value) {
                          if (value != null) {
                            setDialogState(() => selectedMedium = value);
                          }
                        },
                        child: const Column(
                          children: [
                            RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              title: Text('English'),
                              value: 'English',
                            ),
                            RadioListTile<String>(
                              contentPadding: EdgeInsets.zero,
                              title: Text('Hindi'),
                              value: 'Hindi',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final phone = phoneController.text.trim();
                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter your name')),
                      );
                      return;
                    }
                    if (phone.isNotEmpty &&
                        (phone.length != 10 ||
                            !RegExp(r'^[0-9]+$').hasMatch(phone))) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter a valid 10-digit phone number',
                          ),
                        ),
                      );
                      return;
                    }
                    AppData.updateStudent(
                      name: name,
                      phoneNumber: phone,
                      studentClass: int.parse(selectedClass),
                      medium: selectedMedium,
                    );
                    Navigator.pop(dialogContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Profile updated successfully!'),
                      ),
                    );
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      phoneController.dispose();
    });
  }

  void _showLanguageDialog() {
    final current = AppData.student.medium;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Select Language / भाषा चुनें'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              trailing: current == 'English'
                  ? const Icon(Icons.check, color: AppColor.success)
                  : null,
              onTap: () {
                AppData.updateStudent(medium: 'English');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('हिन्दी (Hindi)'),
              trailing: current == 'Hindi'
                  ? const Icon(Icons.check, color: AppColor.success)
                  : null,
              onTap: () {
                AppData.updateStudent(medium: 'Hindi');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDownloadsDialog() {
    final totalChapters = CurriculumData.subjects
        .fold<int>(0, (sum, s) => sum + s.chapters.length);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Offline Content Status'),
        content: Text(
          'All ${CurriculumData.subjects.length} subjects and $totalChapters chapters (with bilingual lessons & quizzes) are stored locally and ready for 100% offline use.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'VidyaTri',
      applicationVersion: '1.0.0',
      applicationLegalese:
          'Offline-first, gamified bilingual educational platform for students (Classes 1–12).',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Student>(
      valueListenable: AppData.studentNotifier,
      builder: (context, student, _) {
        final medium = student.medium;

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _changeProfilePicture,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundImage: student.profileImagePath != null &&
                                student.profileImagePath!.isNotEmpty
                            ? FileImage(File(student.profileImagePath!))
                            : null,
                        child: student.profileImagePath == null ||
                                student.profileImagePath!.isEmpty
                            ? const Icon(Icons.person, size: 50)
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: const BoxDecoration(
                            color: Color(0xFF0F1E35),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  student.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                Text('Level ${student.level} • ${student.xp} XP • ${student.coins} Coins'),
                const SizedBox(height: 10),
                Text(
                  'Class ${student.studentClass} • ${student.medium} Medium',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (student.phoneNumber.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    student.phoneNumber,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _editProfile,
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(AppStrings.t('edit_profile', medium)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Offline Sync Status Card
                ValueListenableBuilder<SyncStatus>(
                  valueListenable: AppData.syncStatusNotifier,
                  builder: (context, status, _) {
                    final pending = AppData.pendingSyncNotifier.value.length;
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          status == SyncStatus.synced
                              ? Icons.cloud_done
                              : status == SyncStatus.syncing
                                  ? Icons.sync
                                  : Icons.cloud_off,
                          color: status == SyncStatus.synced
                              ? AppColor.success
                              : AppColor.accentYellow,
                        ),
                        title: Text(
                          status == SyncStatus.synced
                              ? 'Cloud Sync: Up to date'
                              : status == SyncStatus.syncing
                                  ? 'Syncing...'
                                  : 'Offline Queue: $pending pending',
                        ),
                        trailing: TextButton(
                          onPressed: () async {
                            await AppData.syncPendingOperations();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sync completed!'),
                              ),
                            );
                          },
                          child: const Text('Sync'),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 16),

                // Statistics
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.local_fire_department),
                        title: Text(AppStrings.t('current_streak', medium)),
                        trailing: Text('${student.streak} days'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.menu_book),
                        title: Text(AppStrings.t('completed_chapters', medium)),
                        trailing: Text('${student.completedChapters}'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.quiz),
                        title: Text(AppStrings.t('completed_quizzes', medium)),
                        trailing: Text('${student.completedQuizzes}'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Settings
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.settings),
                        title: Text(
                          AppStrings.t('settings', medium),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const Divider(height: 1),
                      ValueListenableBuilder<ThemeMode>(
                        valueListenable: AppThemeController.themeMode,
                        builder: (context, currentTheme, child) {
                          return ListTile(
                            leading: const Icon(Icons.palette),
                            title: Text(AppStrings.t('theme', medium)),
                            subtitle: Text(_themeName(currentTheme)),
                            trailing: DropdownButton<ThemeMode>(
                              value: currentTheme,
                              underline: const SizedBox(),
                              items: const [
                                DropdownMenuItem(
                                  value: ThemeMode.system,
                                  child: Text('System'),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.light,
                                  child: Text('Light'),
                                ),
                                DropdownMenuItem(
                                  value: ThemeMode.dark,
                                  child: Text('Dark'),
                                ),
                              ],
                              onChanged: (ThemeMode? value) {
                                if (value != null) {
                                  AppThemeController.setTheme(value);
                                }
                              },
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.language),
                        title: Text(AppStrings.t('language', medium)),
                        subtitle: Text(medium),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _showLanguageDialog,
                      ),
                      ListTile(
                        leading: const Icon(Icons.download),
                        title: Text(AppStrings.t('downloads', medium)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _showDownloadsDialog,
                      ),
                      ValueListenableBuilder<bool>(
                        valueListenable: AppData.notificationsEnabledNotifier,
                        builder: (context, enabled, _) {
                          return SwitchListTile(
                            secondary: const Icon(Icons.notifications),
                            title: Text(AppStrings.t('notifications', medium)),
                            value: enabled,
                            onChanged: (val) {
                              AppData.setNotificationsEnabled(val);
                            },
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.smart_toy_outlined),
                        title: Text(AppStrings.t('ai_tutor', medium)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const AiTutorScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.analytics_outlined),
                        title: Text(AppStrings.t('parent_teacher', medium)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const ParentTeacherDashboardScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: Text(AppStrings.t('about', medium)),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: _showAboutDialog,
                      ),
                      ListTile(
                        leading: const Icon(Icons.logout, color: AppColor.error),
                        title: Text(
                          AppStrings.t('logout', medium),
                          style: const TextStyle(color: AppColor.error),
                        ),
                        onTap: () async {
                          await AppData.logout();
                          if (!context.mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                            (_) => false,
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

  String _themeName(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'System Default';
    }
  }
}
