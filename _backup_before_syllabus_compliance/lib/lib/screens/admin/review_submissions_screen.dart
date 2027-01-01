import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/ocean_models.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/ocean_widgets.dart';

/// Admin Review Photo Evidence screen with status filters, zoomable viewer,
/// atomic Approve confirmation, and Reject dialog requiring a feedback reason.
class ReviewSubmissionsScreen extends StatefulWidget {
  const ReviewSubmissionsScreen({super.key});

  @override
  State<ReviewSubmissionsScreen> createState() =>
      _ReviewSubmissionsScreenState();
}

class _ReviewSubmissionsScreenState extends State<ReviewSubmissionsScreen> {
  String _filter = 'all';

  Color _color(String status) {
    switch (status) {
      case SubmissionStatus.approved:
        return AppColors.successGreen;
      case SubmissionStatus.pending:
        return AppColors.warningAmber;
      case SubmissionStatus.rejected:
        return AppColors.errorRed;
      default:
        return AppColors.oceanBlue;
    }
  }

  void _openDetail(ChallengeSubmission sub) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _SubmissionDetailScreen(sub: sub)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<AdminProvider>().allSubmissions;
    final filtered =
        all.where((s) {
          if (_filter == 'all') return true;
          return s.status == _filter;
        }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Review Photo Evidence')),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              children: [
                for (final f in [
                  ('all', 'All'),
                  (SubmissionStatus.pending, 'Pending'),
                  (SubmissionStatus.approved, 'Approved'),
                  (SubmissionStatus.rejected, 'Rejected'),
                ]) ...[
                  ChoiceChip(
                    label: Text(f.$2),
                    selected: _filter == f.$1,
                    onSelected: (_) => setState(() => _filter = f.$1),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child:
                filtered.isEmpty
                    ? const EmptyState(
                      icon: Icons.fact_check_outlined,
                      title: 'No submissions here',
                      subtitle:
                          'Submissions matching this filter will appear here.',
                    )
                    : ListView.separated(
                      padding: const EdgeInsets.all(18),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) {
                        final s = filtered[i];
                        final c = _color(s.status);
                        return OceanCard(
                          padding: const EdgeInsets.all(14),
                          onTap: () => _openDetail(s),
                          child: Row(
                            children: [
                              Container(
                                width: 54,
                                height: 54,
                                decoration: BoxDecoration(
                                  color: c.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(Icons.photo_rounded, color: c),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.challengeTitle,
                                      style:
                                          Theme.of(
                                            context,
                                          ).textTheme.titleMedium,
                                    ),
                                    Text(
                                      '${s.userName} • +${s.rewardPoints} pts • ${s.submittedAt.day}/${s.submittedAt.month}/${s.submittedAt.year}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Chip(
                                label: Text(
                                  SubmissionStatus.label(s.status),
                                  style: TextStyle(
                                    color: c,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                backgroundColor: c.withValues(alpha: 0.14),
                                side: BorderSide.none,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class _SubmissionDetailScreen extends StatefulWidget {
  final ChallengeSubmission sub;
  const _SubmissionDetailScreen({required this.sub});

  @override
  State<_SubmissionDetailScreen> createState() =>
      _SubmissionDetailScreenState();
}

class _SubmissionDetailScreenState extends State<_SubmissionDetailScreen> {
  final _service = FirebaseService();
  String? _downloadUrl;
  bool _loadingUrl = true;
  bool _acting = false;

  @override
  void initState() {
    super.initState();
    _resolvePhoto();
  }

  Future<void> _resolvePhoto() async {
    final path = widget.sub.evidenceStoragePath.trim();
    if (path.isEmpty) {
      if (mounted) {
        setState(() {
          _downloadUrl = null;
          _loadingUrl = false;
        });
      }
      return;
    }
    try {
      final url = await _service.getDownloadUrl(path);
      if (mounted) {
        setState(() {
          _downloadUrl = url.trim().isEmpty ? null : url.trim();
          _loadingUrl = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _downloadUrl = null;
          _loadingUrl = false;
        });
      }
    }
  }

  Future<void> _approve() async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Approve Submission?'),
            content: Text(
              'Award +${widget.sub.rewardPoints} points to ${widget.sub.userName} for "${widget.sub.challengeTitle}"?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.successGreen,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Approve'),
              ),
            ],
          ),
    );
    if (yes != true || !mounted) return;

    final adminUid = context.read<AuthProvider>().uid ?? '';
    setState(() => _acting = true);
    final ok = await context.read<AdminProvider>().approveSubmission(
      widget.sub,
      adminUid,
    );
    if (!mounted) return;
    setState(() => _acting = false);
    showSnack(
      context,
      ok
          ? 'Approved! +${widget.sub.rewardPoints} points awarded.'
          : 'Could not approve (may already be reviewed).',
      isError: !ok,
    );
    if (ok) Navigator.pop(context);
  }

  Future<void> _reject() async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Reject Submission'),
            content: TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason (required)',
                hintText:
                    'Please upload a clearer photo of the completed activity.',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.errorRed,
                ),
                onPressed: () {
                  if (reasonCtrl.text.trim().isEmpty) return;
                  Navigator.pop(ctx, true);
                },
                child: const Text('Reject'),
              ),
            ],
          ),
    );
    if (ok != true || !mounted) return;

    final adminUid = context.read<AuthProvider>().uid ?? '';
    setState(() => _acting = true);
    final done = await context.read<AdminProvider>().rejectSubmission(
      widget.sub.submissionId,
      adminUid,
      reasonCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _acting = false);
    showSnack(
      context,
      done ? 'Submission rejected with feedback.' : 'Action failed.',
      isError: !done,
    );
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.sub;
    final isPending = sub.status == SubmissionStatus.pending;

    return Scaffold(
      appBar: AppBar(title: const Text('Submission Details')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          OceanCard(
            padding: const EdgeInsets.all(14),
            child:
                _loadingUrl
                    ? const SizedBox(
                      height: 220,
                      child: Center(child: CircularProgressIndicator()),
                    )
                    : _downloadUrl == null
                    ? const SizedBox(
                      height: 160,
                      child: Center(
                        child: Text(
                          'No evidence image available or access denied.',
                        ),
                      ),
                    )
                    : SizedBox(
                      height: 290,
                      child: InteractiveViewer(
                        child: OceanImage(
                          imageUrl: _downloadUrl!,
                          fit: BoxFit.contain,
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
          ),
          const SizedBox(height: 14),
          OceanCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.challengeTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text('User: ${sub.userName}'),
                Text('Reward: +${sub.rewardPoints} points'),
                Text('Status: ${SubmissionStatus.label(sub.status)}'),
                Text('Submitted: ${sub.submittedAt}'),
                if (sub.description.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Description:\n${sub.description}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
                if (sub.rejectionReason.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Rejection Reason: ${sub.rejectionReason}',
                    style: const TextStyle(
                      color: AppColors.errorRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (isPending)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _acting ? null : _reject,
                    icon: const Icon(Icons.close_rounded),
                    label: const Text('Reject'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.successGreen,
                    ),
                    onPressed: _acting ? null : _approve,
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Approve'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
