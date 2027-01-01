import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/seed_challenges.dart';
import '../../core/utils/ocean_utils.dart';
import '../../models/achievement_model.dart';
import '../../models/lesson_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/learning_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/species_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/ocean_widgets.dart';
import '../aquarium/aquarium_canvas.dart';
import '../challenges/challenge_detail_screen.dart';
import '../leaderboard/leaderboard_screen.dart';
import '../learning/lesson_detail_screen.dart';
import '../progress/progress_screen.dart';
import '../quiz/quiz_setup_screen.dart';
import '../species/species_detail_screen.dart';
import '../species/species_screen.dart';
import 'notifications_screen.dart';

/// Personalized Home Dashboard showcasing real user progress, daily marine facts,
/// mini aquarium preview, weekly chart, and quick actions.
class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final progressProv = context.watch<ProgressProvider>();
    final learningProv = context.watch<LearningProvider>();
    final speciesProv = context.watch<SpeciesProvider>();
    final challengeProv = context.watch<ChallengeProvider>();
    final authProv = context.watch<AuthProvider>();

    final prog = progressProv.progress;
    final lessons = learningProv.allLessons;
    final lastLesson =
        prog.lastOpenedLessonId.isNotEmpty
            ? learningProv.findById(prog.lastOpenedLessonId)
            : null;
    final continueLesson =
        lastLesson ??
        lessons.firstWhere(
          (l) => !prog.completedLessons.contains(l.id),
          orElse: () => lessons.first,
        );
    final speciesOfDay = speciesProv.speciesOfTheDay;
    final recommended =
        lessons
            .where((l) => !prog.completedLessons.contains(l.id))
            .take(3)
            .toList();
    final activeChallenges = challengeProv.challenges.take(2).toList();
    final nextCreature = progressProv.nextCreature;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              progressProv.refresh(),
              learningProv.loadLessons(),
              speciesProv.loadSpecies(),
              challengeProv.loadChallenges(),
            ]);
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
                children: [
                  // ── Header: Greeting, Avatar, Notifications ──────────
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => onNavigateTab(4),
                        child: CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.oceanBlue,
                          backgroundImage:
                              (userProv.profile?.photoUrl.isNotEmpty ?? false)
                                  ? NetworkImage(userProv.profile!.photoUrl)
                                  : null,
                          child:
                              (userProv.profile?.photoUrl.isEmpty ?? true)
                                  ? Text(
                                    userProv.firstName.isNotEmpty
                                        ? userProv.firstName[0].toUpperCase()
                                        : 'O',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 18,
                                    ),
                                  )
                                  : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, ${userProv.firstName}!',
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(fontSize: 21),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              progressProv.level,
                              style: const TextStyle(
                                color: AppColors.turquoise,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Leaderboard shortcut
                      IconButton(
                        tooltip: 'Leaderboard',
                        onPressed:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LeaderboardScreen(),
                              ),
                            ),
                        icon: const Icon(Icons.leaderboard_rounded),
                      ),
                      // Notification bell with unread badge
                      Stack(
                        children: [
                          IconButton(
                            tooltip: 'Notifications',
                            onPressed:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const NotificationsScreen(),
                                  ),
                                ),
                            icon: const Icon(Icons.notifications_outlined),
                          ),
                          if (progressProv.unreadNotificationsCount > 0)
                            Positioned(
                              right: 8,
                              top: 8,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.coralOrange,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${progressProv.unreadNotificationsCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Optional email verification reminder banner
                  if (authProv.user != null && !authProv.user!.emailVerified)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OceanCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        color: AppColors.warningAmber.withValues(alpha: 0.14),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.mark_email_unread_outlined,
                              color: AppColors.warningAmber,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'Verify your email address to secure your account.',
                                style: TextStyle(fontSize: 12.5),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                await authProv.resendVerificationEmail();
                                if (context.mounted) {
                                  showOceanSnackBar(
                                    context,
                                    'Verification email resent!',
                                  );
                                }
                              },
                              child: const Text('Resend'),
                            ),
                          ],
                        ),
                      ),
                    ),

                  // ── Hero Stats Banner ────────────────────────────────
                  ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: SizedBox(
                      height: 205,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const OceanImage(imageUrl: AppAssets.heroOcean),
                          Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xDD032B43), Color(0x660077B6)],
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.turquoise.withValues(
                                      alpha: 0.25,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    AppConstants.sdgLabel,
                                    style: TextStyle(
                                      color: AppColors.lightMint,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Discover the wonders\nbeneath the waves.',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                                const Spacer(),
                                Row(
                                  children: [
                                    _StatPill(
                                      icon: Icons.stars_rounded,
                                      label: '${progressProv.totalPoints} pts',
                                      color: AppColors.coralOrange,
                                    ),
                                    const SizedBox(width: 10),
                                    _StatPill(
                                      icon: Icons.local_fire_department_rounded,
                                      label:
                                          '${progressProv.currentStreak} day streak',
                                      color: AppColors.warningAmber,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    minHeight: 6,
                                    value: UserLevelHelper.progressToNextLevel(
                                      progressProv.totalPoints,
                                    ),
                                    backgroundColor: Colors.white.withValues(
                                      alpha: 0.22,
                                    ),
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppColors.turquoise,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Quick Actions (4 Tiles) ──────────────────────────
                  Row(
                    children: [
                      _QuickActionTile(
                        icon: Icons.pets_rounded,
                        label: 'Species',
                        color: AppColors.oceanBlue,
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SpeciesScreen(),
                              ),
                            ),
                      ),
                      const SizedBox(width: 10),
                      _QuickActionTile(
                        icon: Icons.bolt_rounded,
                        label: 'Daily Quiz',
                        color: AppColors.coralOrange,
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const QuizSetupScreen(),
                              ),
                            ),
                      ),
                      const SizedBox(width: 10),
                      _QuickActionTile(
                        icon: Icons.eco_rounded,
                        label: 'Challenges',
                        color: AppColors.turquoise,
                        onTap: () => onNavigateTab(3),
                      ),
                      const SizedBox(width: 10),
                      _QuickActionTile(
                        icon: Icons.insights_rounded,
                        label: 'Progress',
                        color: AppColors.successGreen,
                        onTap:
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ProgressScreen(),
                              ),
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // ── 1. Continue Learning ─────────────────────────────
                  SectionHeader(
                    title: 'Continue Learning',
                    actionLabel: 'All Lessons',
                    onAction: () => onNavigateTab(1),
                  ),
                  const SizedBox(height: 8),
                  OceanCard(
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    LessonDetailScreen(lesson: continueLesson),
                          ),
                        ),
                    child: Row(
                      children: [
                        OceanImage(
                          imageUrl: continueLesson.imageUrl,
                          width: 78,
                          height: 78,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                continueLesson.category,
                                style: const TextStyle(
                                  color: AppColors.oceanBlue,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                continueLesson.title,
                                style: Theme.of(context).textTheme.titleMedium,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${prog.completedLessons.length}/${lessons.length} lessons completed • ${continueLesson.duration}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const CircleAvatar(
                          backgroundColor: AppColors.coralOrange,
                          child: Icon(
                            Icons.play_arrow_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── 2. My Aquarium Preview ───────────────────────────
                  SectionHeader(
                    title: 'My Virtual Aquarium',
                    actionLabel: 'View Aquarium',
                    onAction: () => onNavigateTab(2),
                  ),
                  const SizedBox(height: 8),
                  OceanCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () => onNavigateTab(2),
                    child: Column(
                      children: [
                        AnimatedAquariumTank(
                          points: progressProv.totalPoints,
                          height: 150,
                          interactive: false,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${progressProv.unlockedCreatures.length} / 9 rewards unlocked',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    nextCreature != null
                                        ? 'Next: ${nextCreature.name} at ${nextCreature.requiredPoints} pts'
                                        : 'All aquarium rewards unlocked!',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: AppColors.oceanBlue,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── 3. Species of the Day ────────────────────────────
                  SectionHeader(
                    title: 'Species of the Day',
                    actionLabel: 'Explore',
                    onAction:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SpeciesScreen(),
                          ),
                        ),
                  ),
                  const SizedBox(height: 8),
                  OceanCard(
                    onTap:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) =>
                                    SpeciesDetailScreen(species: speciesOfDay),
                          ),
                        ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        OceanImage(
                          imageUrl: speciesOfDay.imageUrl,
                          width: 92,
                          height: 92,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ConservationStatusBadge(
                                status: speciesOfDay.status,
                                compact: true,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                speciesOfDay.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                speciesOfDay.fact,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── 4. Daily Ocean Fact ──────────────────────────────
                  OceanCard(
                    color: AppColors.deepOceanNavy,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.brightAqua.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.lightbulb_rounded,
                            color: AppColors.lightMint,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'DAILY OCEAN FACT',
                                style: TextStyle(
                                  color: AppColors.turquoise,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.9,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                getDailyOceanFact(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  height: 1.45,
                                  fontSize: 13.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── 5. Weekly Learning Progress Chart ────────────────
                  SectionHeader(
                    title: 'Weekly Learning Activity',
                    actionLabel: 'Details',
                    onAction:
                        () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ProgressScreen(),
                          ),
                        ),
                  ),
                  const SizedBox(height: 8),
                  OceanCard(
                    child: SizedBox(
                      height: 170,
                      child: _WeeklyActivityChart(
                        weeklyMap: prog.weeklyActivity,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // ── 6. Recommended Lessons ───────────────────────────
                  if (recommended.isNotEmpty) ...[
                    SectionHeader(
                      title: 'Recommended Lessons',
                      actionLabel: 'See all',
                      onAction: () => onNavigateTab(1),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 196,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: recommended.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder:
                            (_, i) => _MiniLessonCard(lesson: recommended[i]),
                      ),
                    ),
                    const SizedBox(height: 22),
                  ],

                  // ── 7. Active Challenges ─────────────────────────────
                  SectionHeader(
                    title: 'Active Challenges',
                    actionLabel: 'Explore',
                    onAction: () => onNavigateTab(3),
                  ),
                  const SizedBox(height: 8),
                  for (final ch in activeChallenges) ...[
                    OceanCard(
                      padding: const EdgeInsets.all(14),
                      onTap:
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (_) => ChallengeDetailScreen(challenge: ch),
                            ),
                          ),
                      child: Row(
                        children: [
                          OceanImage(
                            imageUrl: ch.imageUrl,
                            width: 64,
                            height: 64,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ch.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${ch.duration} • +${ch.points} pts',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.coralOrange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _StatPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: OceanCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        onTap: onTap,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniLessonCard extends StatelessWidget {
  final LessonModel lesson;
  const _MiniLessonCard({required this.lesson});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 210,
      child: OceanCard(
        padding: EdgeInsets.zero,
        onTap:
            () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LessonDetailScreen(lesson: lesson),
              ),
            ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            OceanImage(
              imageUrl: lesson.imageUrl,
              height: 102,
              width: double.infinity,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleMedium?.copyWith(fontSize: 13.5),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${lesson.duration} • +${lesson.points} pts',
                    style: const TextStyle(
                      color: AppColors.turquoise,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyActivityChart extends StatelessWidget {
  final Map<String, int> weeklyMap;
  const _WeeklyActivityChart({required this.weeklyMap});

  @override
  Widget build(BuildContext context) {
    final days = OceanDateUtils.last7Days();
    final values =
        days
            .map((d) => (weeklyMap[OceanDateUtils.dayKey(d)] ?? 0).toDouble())
            .toList();
    final maxVal = values.fold<double>(10, (m, v) => v > m ? v : m) + 5;

    return BarChart(
      BarChartData(
        maxY: maxVal,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, _) {
                final idx = val.toInt();
                if (idx < 0 || idx >= days.length) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    OceanDateUtils.shortDayLabel(days[idx]),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (int i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i] == 0 ? 1.2 : values[i],
                  width: 18,
                  borderRadius: BorderRadius.circular(8),
                  color:
                      values[i] == 0
                          ? AppColors.lightMint
                          : AppColors.turquoise,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
