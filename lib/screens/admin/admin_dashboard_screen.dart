import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/content_provider.dart';
import '../../providers/progress_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../login_screen.dart';
import 'manage_challenges_screen.dart';
import 'manage_lessons_screen.dart';
import 'manage_quiz_screen.dart';
import 'manage_species_screen.dart';
import 'review_submissions_screen.dart';
import 'view_users_screen.dart';

/// Role-protected Admin Dashboard using the existing OceanLearn visual identity.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _started = false;
  bool _seeding = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started && context.read<AuthProvider>().isAdmin) {
      _started = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<ContentProvider>().startListening(
          includeUnpublished: true,
        );
        context.read<AdminProvider>().startListening();
      });
    }
  }

  Future<void> _seedContent() async {
    setState(() => _seeding = true);
    final admin = context.read<AdminProvider>();
    final counts = await admin.seedMissingContent();
    if (!mounted) return;
    setState(() => _seeding = false);
    if (counts == null) {
      showSnack(context, admin.errorMessage, isError: true);
      return;
    }
    showSnack(
      context,
      'Imported: ${counts['lessons']} lessons, ${counts['species']} species, ${counts['quizQuestions']} quiz Qs, ${counts['activities']} challenges.',
    );
  }

  Future<void> _logout() async {
    context.read<AdminProvider>().clear();
    context.read<ProgressProvider>().clear();
    context.read<ChallengeProvider>().clear();
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Access Denied')),
        body: const EmptyState(
          icon: Icons.lock_rounded,
          title: 'Administrator Access Required',
          subtitle: 'Normal user accounts cannot open the Admin Dashboard.',
        ),
      );
    }

    final content = context.watch<ContentProvider>();
    final admin = context.watch<AdminProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Import Expanded Seed Data',
            onPressed: _seeding ? null : _seedContent,
            icon:
                _seeding
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                    : const Icon(Icons.cloud_upload_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
            children: [
              // Welcome Banner
              OceanCard(
                color: AppColors.deepOceanNavy,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ADMINISTRATION PORTAL',
                      style: TextStyle(
                        color: AppColors.turquoise,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Welcome, ${auth.firstName}!',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Manage OceanLearn educational content and review photo evidence.',
                      style: TextStyle(
                        color: AppColors.lightMint,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Live Firestore Statistics Grid
              const SectionHeader(title: 'Overview Statistics'),
              const SizedBox(height: 8),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.75,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _StatCard(
                    'Registered Users',
                    '${admin.users.length}',
                    AppColors.oceanBlue,
                  ),
                  _StatCard(
                    'Pending Reviews',
                    '${admin.pendingCount}',
                    AppColors.warningAmber,
                  ),
                  _StatCard(
                    'Approved',
                    '${admin.approvedCount}',
                    AppColors.successGreen,
                  ),
                  _StatCard(
                    'Rejected',
                    '${admin.rejectedCount}',
                    AppColors.errorRed,
                  ),
                  _StatCard(
                    'Lessons',
                    '${content.lessons.length}',
                    AppColors.turquoise,
                  ),
                  _StatCard(
                    'Marine Species',
                    '${content.species.length}',
                    AppColors.brightAqua,
                  ),
                  _StatCard(
                    'Quiz Questions',
                    '${content.quizQuestions.length}',
                    AppColors.coralOrange,
                  ),
                  _StatCard(
                    'Challenges',
                    '${content.activities.length}',
                    AppColors.deepOceanNavy,
                  ),
                ],
              ),
              const SizedBox(height: 22),

              // Management Cards
              const SectionHeader(title: 'Management'),
              const SizedBox(height: 8),
              _MenuCard(
                icon: Icons.menu_book_rounded,
                color: AppColors.oceanBlue,
                title: 'Manage Lessons',
                subtitle:
                    'Add, edit multi-section content, images & publish status',
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManageLessonsScreen(),
                      ),
                    ),
              ),
              _MenuCard(
                icon: Icons.pets_rounded,
                color: AppColors.brightAqua,
                title: 'Manage Marine Species',
                subtitle: 'Add, edit species details, IUCN status & images',
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManageSpeciesScreen(),
                      ),
                    ),
              ),
              _MenuCard(
                icon: Icons.quiz_rounded,
                color: AppColors.coralOrange,
                title: 'Manage Quiz Questions',
                subtitle: 'Add, edit, delete questions & explanations',
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManageQuizScreen(),
                      ),
                    ),
              ),
              _MenuCard(
                icon: Icons.eco_rounded,
                color: AppColors.turquoise,
                title: 'Manage Challenges',
                subtitle: 'Edit instructions, reward points & active status',
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ManageChallengesScreen(),
                      ),
                    ),
              ),
              _MenuCard(
                icon: Icons.fact_check_rounded,
                color: AppColors.warningAmber,
                title: 'Review Photo Evidence (${admin.pendingCount} pending)',
                subtitle: 'Inspect uploaded evidence and approve or reject',
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReviewSubmissionsScreen(),
                      ),
                    ),
              ),
              _MenuCard(
                icon: Icons.people_alt_rounded,
                color: AppColors.successGreen,
                title: 'View Users',
                subtitle: 'Read-only list of learners and their progress',
                onTap:
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ViewUsersScreen(),
                      ),
                    ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _seeding ? null : _seedContent,
                icon: const Icon(Icons.dataset_rounded),
                label: const Text('Import Missing Expanded Seed Content'),
              ),
              const SizedBox(height: 10),
              FilledButton.icon(
                onPressed: _logout,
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

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return OceanCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OceanCard(
        padding: const EdgeInsets.all(14),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
          ],
        ),
      ),
    );
  }
}
