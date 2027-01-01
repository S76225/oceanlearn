import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/ocean_widgets.dart';
import 'admin/admin_dashboard_screen.dart';
import 'login_screen.dart';
import 'my_submissions_screen.dart';
import 'progress_screen.dart';
import 'species_screen.dart';

/// Clean Profile & Settings screen keeping only core student-project features.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _editNameDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final controller = TextEditingController(text: auth.userName);
    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Edit Profile Name'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(labelText: 'Full Name'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (controller.text.trim().isEmpty) return;
                  final ok = await auth.updateName(controller.text);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  showSnack(
                    context,
                    ok ? 'Name updated!' : auth.errorMessage,
                    isError: !ok,
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showInfo(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title),
            content: Text(content),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    context.read<ProgressProvider>().clear();
    context.read<ChallengeProvider>().clear();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final progress = context.watch<ProgressProvider>();
    final themeProv = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              OceanCard(
                color: AppColors.deepOceanNavy,
                padding: const EdgeInsets.all(22),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: AppColors.brightAqua,
                      child: Text(
                        auth.firstName.isNotEmpty
                            ? auth.firstName[0].toUpperCase()
                            : 'O',
                        style: const TextStyle(
                          color: AppColors.deepOceanNavy,
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      auth.userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      auth.userEmail,
                      style: const TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        Chip(
                          backgroundColor: AppColors.turquoise.withValues(
                            alpha: 0.28,
                          ),
                          side: BorderSide.none,
                          label: Text(
                            progress.userLevel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Chip(
                          backgroundColor: AppColors.coralOrange.withValues(
                            alpha: 0.3,
                          ),
                          side: BorderSide.none,
                          label: Text(
                            '${progress.totalPoints} pts',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              OceanCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Edit Profile Name'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _editNameDialog(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.emoji_events_outlined),
                      title: const Text('My Progress'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProgressScreen(),
                            ),
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_border_rounded),
                      title: Text(
                        'Favourite Species (${progress.favouriteSpecies.length})',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) =>
                                      const SpeciesScreen(favouritesOnly: true),
                            ),
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.fact_check_outlined),
                      title: const Text('My Challenge Submissions'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MySubmissionsScreen(),
                            ),
                          ),
                    ),
                    if (auth.isAdmin) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: AppColors.coralOrange,
                        ),
                        title: const Text('Admin Dashboard'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminDashboardScreen(),
                              ),
                            ),
                      ),
                    ],
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Dark Mode'),
                      value: themeProv.isDarkMode,
                      onChanged:
                          (v) => themeProv.toggleDarkMode(v, uid: auth.uid),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              OceanCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.waves_rounded),
                      title: const Text('About OceanLearn'),
                      onTap:
                          () => _showInfo(
                            context,
                            'About OceanLearn',
                            'OceanLearn is a marine conservation education mobile application built with Flutter, Dart, Provider, and Firebase for CSM3114.',
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.public_rounded),
                      title: const Text('About SDG 14 – Life Below Water'),
                      onTap:
                          () => _showInfo(
                            context,
                            'SDG 14 – Life Below Water',
                            'United Nations Sustainable Development Goal 14 promotes conserving and sustainably using our oceans, seas, and marine resources.',
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              FilledButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
