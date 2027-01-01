import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/challenge_model.dart';
import '../../models/lesson_model.dart';
import '../../models/species_model.dart';
import '../../providers/learning_provider.dart';
import '../../providers/species_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/ocean_widgets.dart';

/// Role-based Admin Management Dashboard.
/// Protected in the UI AND enforced server-side via Firestore Security Rules.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _db = FirestoreService();
  late final TabController _tabs = TabController(length: 3, vsync: this);
  Map<String, int> _stats = {};
  bool _seeding = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final s = await _db.getAdminStats();
      if (mounted) setState(() => _stats = s);
    } catch (_) {}
  }

  Future<void> _seedContent() async {
    setState(() => _seeding = true);
    try {
      final added = await _db.seedDatabaseIfMissing();
      if (!mounted) return;
      await _loadStats();
      if (!mounted) return;
      await context.read<LearningProvider>().loadLessons();
      if (!mounted) return;
      await context.read<SpeciesProvider>().loadSpecies();
      if (!mounted) return;
      showOceanSnackBar(
        context,
        'Seeded: ${added['lessons']} lessons, ${added['species']} species, ${added['quizQuestions']} quiz Qs, ${added['challenges']} challenges.',
      );
    } catch (e) {
      if (mounted) {
        showOceanSnackBar(
          context,
          'Seed failed. Ensure your admin rules are deployed.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
  }

  Future<void> _reviewSubmission(
    ChallengeSubmissionModel sub,
    bool approve,
  ) async {
    final feedbackCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text(approve ? 'Approve Submission' : 'Reject Submission'),
            content: TextField(
              controller: feedbackCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText:
                    approve ? 'Optional praise note' : 'Rejection feedback',
                hintText:
                    approve
                        ? 'Great job protecting our ocean!'
                        : 'Please upload a clearer photo of your activity.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor:
                      approve ? AppColors.successGreen : AppColors.errorRed,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  approve ? 'Approve (+${sub.rewardPoints} pts)' : 'Reject',
                ),
              ),
            ],
          ),
    );
    if (confirm != true) return;
    try {
      await _db.reviewChallengeSubmission(
        submission: sub,
        approve: approve,
        feedback: feedbackCtrl.text,
      );
      await _loadStats();
      if (mounted) {
        showOceanSnackBar(
          context,
          approve ? 'Submission approved!' : 'Submission rejected.',
        );
      }
    } catch (e) {
      if (mounted) {
        showOceanSnackBar(context, 'Action failed: $e', isError: true);
      }
    }
  }

  void _showAddLessonDialog() {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final contentCtrl = TextEditingController();
    String category = AppConstants.learningCategories[1];

    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Add Lesson'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      for (final c in AppConstants.learningCategories.skip(1))
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (v) {
                      if (v != null) category = v;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Short Description',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: contentCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Content Body',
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
                  if (titleCtrl.text.trim().isEmpty) return;
                  final lesson = LessonModel(
                    id: 'lesson_${DateTime.now().millisecondsSinceEpoch}',
                    title: titleCtrl.text.trim(),
                    category: category,
                    duration: '5 min',
                    points: 10,
                    imageUrl:
                        'https://images.unsplash.com/photo-1546026423-cc4642628d2b?w=900',
                    description: descCtrl.text.trim(),
                    content: contentCtrl.text.trim(),
                  );
                  final learningProv = context.read<LearningProvider>();
                  await _db.upsertLesson(lesson);
                  if (ctx.mounted) Navigator.pop(ctx);
                  await learningProv.loadLessons();
                  await _loadStats();
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  void _showAddSpeciesDialog() {
    final nameCtrl = TextEditingController();
    final sciCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String status = 'Vulnerable';

    showDialog<void>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Add Species'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Common Name'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: sciCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Scientific Name',
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'IUCN Status'),
                    items: [
                      for (final s in AppConstants.conservationStatuses.skip(1))
                        DropdownMenuItem(value: s, child: Text(s)),
                    ],
                    onChanged: (v) {
                      if (v != null) status = v;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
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
                  if (nameCtrl.text.trim().isEmpty) return;
                  final sp = SpeciesModel(
                    id: 'species_${DateTime.now().millisecondsSinceEpoch}',
                    name: nameCtrl.text.trim(),
                    scientificName: sciCtrl.text.trim(),
                    category: 'Fish',
                    status: status,
                    habitat: 'Tropical coastal reefs',
                    diet: 'Marine organisms',
                    distribution: 'Malaysia / Indo-Pacific',
                    foundInMalaysia: true,
                    imageUrl:
                        'https://images.unsplash.com/photo-1583212292454-1fe6229603b7?w=900',
                    description: descCtrl.text.trim(),
                    threats: 'Pollution and habitat loss.',
                    conservationMethods: 'Marine protected areas.',
                    fact: 'Protected marine biodiversity species.',
                    sourceReference: 'IUCN Red List',
                  );
                  final speciesProv = context.read<SpeciesProvider>();
                  await _db.upsertSpecies(sp);
                  if (ctx.mounted) Navigator.pop(ctx);
                  await speciesProv.loadSpecies();
                  await _loadStats();
                },
                child: const Text('Save'),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<UserProvider>().isAdmin;
    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Restricted')),
        body: const EmptyStateWidget(
          icon: Icons.lock_rounded,
          title: 'Admin Access Required',
          subtitle:
              'Only authorized administrators assigned via trusted backend configuration can access this portal.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Import Seed Data',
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
        ],
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Submissions'),
            Tab(text: 'Content'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          // Overview Tab
          ListView(
            padding: const EdgeInsets.all(18),
            children: [
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 1.5,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _StatBox(
                    'Total Users',
                    '${_stats['users'] ?? '-'}',
                    AppColors.oceanBlue,
                  ),
                  _StatBox(
                    'Pending Reviews',
                    '${_stats['pending'] ?? '-'}',
                    AppColors.warningAmber,
                  ),
                  _StatBox(
                    'Lessons',
                    '${_stats['lessons'] ?? '-'}',
                    AppColors.turquoise,
                  ),
                  _StatBox(
                    'Species',
                    '${_stats['species'] ?? '-'}',
                    AppColors.coralOrange,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _seeding ? null : _seedContent,
                icon: const Icon(Icons.dataset_rounded),
                label: const Text('Safe Import Seed Content to Firestore'),
              ),
            ],
          ),

          // Pending Challenge Submissions Review Tab
          StreamBuilder<List<ChallengeSubmissionModel>>(
            stream: _db.watchAllPendingSubmissions(),
            builder: (_, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final subs = snap.data ?? [];
              if (subs.isEmpty) {
                return const EmptyStateWidget(
                  icon: Icons.verified_rounded,
                  title: 'No pending submissions',
                  subtitle: 'All user conservation evidence has been reviewed.',
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: subs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) {
                  final s = subs[i];
                  return OceanCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.challengeTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text('By: ${s.userName} • +${s.rewardPoints} pts'),
                        if (s.reflection.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text('Reflection: ${s.reflection}'),
                        ],
                        if (s.photoUrl.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          OceanImage(
                            imageUrl: s.photoUrl,
                            height: 180,
                            width: double.infinity,
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => _reviewSubmission(s, false),
                                child: const Text('Reject'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton(
                                onPressed: () => _reviewSubmission(s, true),
                                child: const Text('Approve'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),

          // Content CRUD Tab
          ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _showAddLessonDialog,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Lesson'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _showAddSpeciesDialog,
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add Species'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const SectionHeader(title: 'Lessons'),
              for (final l in context.watch<LearningProvider>().allLessons)
                ListTile(
                  title: Text(l.title),
                  subtitle: Text(l.category),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: AppColors.errorRed,
                    ),
                    onPressed: () async {
                      await _db.deleteLesson(l.id);
                      if (!context.mounted) return;
                      await context.read<LearningProvider>().loadLessons();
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

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatBox(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return OceanCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
