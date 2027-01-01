import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/ocean_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/leaderboard_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../admin/admin_dashboard_screen.dart';
import '../authentication/login_screen.dart';
import '../progress/eco_impact_screen.dart';
import '../progress/progress_screen.dart';
import '../quiz/quiz_history_screen.dart';
import '../species/species_screen.dart';

/// Complete Profile & Settings screen: profile photo upload, edit profile,
/// saved lessons, favourite species, challenge submissions, dark mode,
/// leaderboard opt-out, change password, account deletion, and admin portal link.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _changePhoto(BuildContext context) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 640,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;
      final ok = await context.read<UserProvider>().updateProfilePhoto(bytes);
      if (!context.mounted) return;
      showOceanSnackBar(
        context,
        ok
            ? 'Profile picture updated!'
            : context.read<UserProvider>().errorMessage,
        isError: !ok,
      );
    } catch (_) {
      if (context.mounted) {
        showOceanSnackBar(context, 'Could not pick image.', isError: true);
      }
    }
  }

  void _showEditProfileDialog(BuildContext context) {
    final userProv = context.read<UserProvider>();
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: userProv.displayName);

    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Edit Profile'),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: nameCtrl,
                validator: OceanValidators.requiredName,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final ok = await userProv.updateProfile(name: nameCtrl.text);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  showOceanSnackBar(
                    context,
                    ok ? 'Profile saved!' : userProv.errorMessage,
                    isError: !ok,
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Change Password'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentCtrl,
                    obscureText: true,
                    validator: OceanValidators.password,
                    decoration: const InputDecoration(
                      labelText: 'Current Password',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: newCtrl,
                    obscureText: true,
                    validator: OceanValidators.password,
                    decoration: const InputDecoration(
                      labelText: 'New Password',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: confirmCtrl,
                    obscureText: true,
                    validator:
                        (v) => OceanValidators.confirmPassword(v, newCtrl.text),
                    decoration: const InputDecoration(
                      labelText: 'Confirm Password',
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final auth = context.read<AuthProvider>();
                  final ok = await auth.changePassword(
                    currentPassword: currentCtrl.text,
                    newPassword: newCtrl.text,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  showOceanSnackBar(
                    context,
                    ok ? 'Password updated successfully!' : auth.errorMessage,
                    isError: !ok,
                  );
                },
                child: const Text('Update'),
              ),
            ],
          ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final needsPassword =
        auth.user?.providerData.any((p) => p.providerId == 'password') ?? false;
    final passCtrl = TextEditingController();

    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Account?'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This permanently deletes your profile, progress, quiz history, and private records. This action cannot be undone.',
                ),
                if (needsPassword) ...[
                  const SizedBox(height: 14),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirm your password',
                    ),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.errorRed,
                ),
                onPressed: () async {
                  final ok = await auth.deleteAccount(
                    password: needsPassword ? passCtrl.text : null,
                  );
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                  if (ok) {
                    _clearAllUserProviders(context);
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (_) => false,
                    );
                  } else {
                    showOceanSnackBar(
                      context,
                      auth.errorMessage,
                      isError: true,
                    );
                  }
                },
                child: const Text('Delete Permanently'),
              ),
            ],
          ),
    );
  }

  void _showMySubmissionsSheet(BuildContext context) {
    final subs = context.read<ChallengeProvider>().userSubmissions;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder:
          (ctx) =>
              subs.isEmpty
                  ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: EmptyStateWidget(
                      icon: Icons.eco_outlined,
                      title: 'No challenge submissions yet',
                      subtitle:
                          'Start a challenge and upload photo evidence to track it here.',
                    ),
                  )
                  : ListView.separated(
                    padding: const EdgeInsets.all(18),
                    itemCount: subs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final s = subs[i];
                      return OceanCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.challengeTitle,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Status: ${s.status} • ${OceanDateUtils.formatDate(s.submittedAt)}',
                            ),
                            if (s.adminFeedback.isNotEmpty)
                              Text('Feedback: ${s.adminFeedback}'),
                          ],
                        ),
                      );
                    },
                  ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ],
          ),
    );
  }

  void _clearAllUserProviders(BuildContext context) {
    context.read<UserProvider>().clear();
    context.read<ProgressProvider>().clear();
    context.read<ChallengeProvider>().clear();
    context.read<LeaderboardProvider>().clear();
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AuthProvider>().signOut();
    if (!context.mounted) return;
    _clearAllUserProviders(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final progressProv = context.watch<ProgressProvider>();
    final themeProv = context.watch<ThemeProvider>();
    final profile = userProv.profile;
    final authEmail = context.watch<AuthProvider>().user?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
            children: [
              // Profile Header Card
              OceanCard(
                color: AppColors.deepOceanNavy,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 42,
                          backgroundColor: AppColors.brightAqua,
                          backgroundImage:
                              (profile?.photoUrl.isNotEmpty ?? false)
                                  ? NetworkImage(profile!.photoUrl)
                                  : null,
                          child:
                              (profile?.photoUrl.isEmpty ?? true)
                                  ? Text(
                                    userProv.firstName.isNotEmpty
                                        ? userProv.firstName[0].toUpperCase()
                                        : 'O',
                                    style: const TextStyle(
                                      color: AppColors.deepOceanNavy,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  )
                                  : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: InkWell(
                            onTap: () => _changePhoto(context),
                            child: const CircleAvatar(
                              radius: 15,
                              backgroundColor: AppColors.coralOrange,
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      userProv.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      profile?.email.isNotEmpty == true
                          ? profile!.email
                          : authEmail,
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
                            alpha: 0.25,
                          ),
                          side: BorderSide.none,
                          label: Text(
                            progressProv.level,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Chip(
                          backgroundColor: AppColors.coralOrange.withValues(
                            alpha: 0.28,
                          ),
                          side: BorderSide.none,
                          label: Text(
                            '${progressProv.totalPoints} pts',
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

              // Admin Dashboard link (visible only for admin accounts)
              if (userProv.isAdmin) ...[
                OceanCard(
                  color: AppColors.coralOrange.withValues(alpha: 0.14),
                  onTap:
                      () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminDashboardScreen(),
                        ),
                      ),
                  child: const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.coralOrange,
                    ),
                    title: Text(
                      'Admin Management Portal',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(
                      'Manage content & review pending challenge submissions',
                    ),
                    trailing: Icon(Icons.chevron_right_rounded),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Collections & Progress
              OceanCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_outlined),
                      title: const Text('Edit Profile'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showEditProfileDialog(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.insights_rounded),
                      title: const Text('My Progress & Achievements'),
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
                      leading: const Icon(Icons.eco_outlined),
                      title: const Text('Eco Impact Tracker'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const EcoImpactScreen(),
                            ),
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.bookmark_border_rounded),
                      title: Text(
                        'Saved Lessons (${progressProv.progress.bookmarkedLessons.length})',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        context.read<LearningProvider>().setShowSavedOnly(true);
                        showOceanSnackBar(
                          context,
                          'Open the Learn tab to browse your bookmarked lessons.',
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.favorite_border_rounded),
                      title: Text(
                        'Favourite Species (${progressProv.progress.favouriteSpecies.length})',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SpeciesScreen(),
                            ),
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.history_rounded),
                      title: const Text('Quiz History'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const QuizHistoryScreen(),
                            ),
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.fact_check_outlined),
                      title: const Text('My Challenge Submissions'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showMySubmissionsSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Preferences
              OceanCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text('Dark Mode'),
                      value: themeProv.isDarkMode,
                      onChanged: (v) => themeProv.toggleDarkMode(v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.leaderboard_outlined),
                      title: const Text('Appear on Public Leaderboard'),
                      value: profile?.showOnLeaderboard ?? true,
                      onChanged:
                          (v) => userProv.updateProfile(
                            name: userProv.displayName,
                            showOnLeaderboard: v,
                          ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(Icons.notifications_outlined),
                      title: const Text('Daily Learning Reminders'),
                      value: profile?.dailyReminderEnabled ?? true,
                      onChanged:
                          (v) => userProv.updateProfile(
                            name: userProv.displayName,
                            dailyReminderEnabled: v,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Security & About
              OceanCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.lock_outline_rounded),
                      title: const Text('Change Password'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showChangePasswordDialog(context),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.waves_rounded),
                      title: const Text('About OceanLearn'),
                      onTap:
                          () => _showInfoDialog(
                            context,
                            'About OceanLearn',
                            'OceanLearn is a marine conservation education mobile app built with Flutter and Firebase for university final project ${AppConstants.courseCode}.',
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.public_rounded),
                      title: const Text('About SDG 14 – Life Below Water'),
                      onTap:
                          () => _showInfoDialog(
                            context,
                            'SDG 14 – Life Below Water',
                            'United Nations Sustainable Development Goal 14 aims to conserve and sustainably use the oceans, seas, and marine resources for sustainable development.',
                          ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: const Text('Privacy Information'),
                      onTap:
                          () => _showInfoDialog(
                            context,
                            'Privacy Information',
                            'Your email address is never shown on the public leaderboard. Challenge photo evidence is stored privately in Firebase Storage and only accessible to you and authorized administrators.',
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              FilledButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Log Out'),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => _showDeleteAccountDialog(context),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.errorRed,
                ),
                icon: const Icon(Icons.delete_forever_outlined),
                label: const Text('Delete Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
