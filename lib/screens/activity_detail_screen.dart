import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../models/ocean_models.dart';
import '../providers/auth_provider.dart';
import '../providers/challenge_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/ocean_widgets.dart';

/// Challenge Details & Photo Evidence Submission screen compatible with
/// both Android (camera/gallery) and Flutter Web (file picker via XFile bytes).
/// Encodes compressed photos as data URIs stored in Cloud Firestore.
class ActivityDetailScreen extends StatefulWidget {
  final ConservationActivity activity;
  const ActivityDetailScreen({super.key, required this.activity});

  @override
  State<ActivityDetailScreen> createState() => _ActivityDetailScreenState();
}

class _ActivityDetailScreenState extends State<ActivityDetailScreen> {
  // Keep encoded image well under Firestore's 1 MB document limit.
  static const int _maxBytes = 700 * 1024;

  final _picker = ImagePicker();
  final _descCtrl = TextEditingController();
  Uint8List? _imageBytes;
  String? _fileName;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 960,
        imageQuality: 70,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > _maxBytes) {
        if (mounted) {
          showSnack(
            context,
            'Image is too large. Please choose a smaller photo (under 700 KB).',
            isError: true,
          );
        }
        return;
      }
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _fileName = file.name;
      });
    } catch (_) {
      if (mounted) {
        showSnack(
          context,
          'Could not open camera/gallery on this device.',
          isError: true,
        );
      }
    }
  }

  Future<void> _startChallenge() async {
    final auth = context.read<AuthProvider>();
    if (auth.uid == null) return;
    final ok = await context.read<ChallengeProvider>().startChallenge(
      uid: auth.uid!,
      userName: auth.userName,
      challenge: widget.activity,
    );
    if (!mounted) return;
    if (ok) {
      showSnack(context, 'Challenge started! Submit your photo when ready.');
    } else {
      showSnack(
        context,
        context.read<ChallengeProvider>().errorMessage,
        isError: true,
      );
    }
  }

  Future<void> _submitEvidence(String? existingId) async {
    final auth = context.read<AuthProvider>();
    if (auth.uid == null) return;

    if (_imageBytes == null || _imageBytes!.isEmpty) {
      showSnack(
        context,
        'Please select a photo as evidence before submitting.',
        isError: true,
      );
      return;
    }

    final dataUri = 'data:image/jpeg;base64,${base64Encode(_imageBytes!)}';

    final ok = await context.read<ChallengeProvider>().submitEvidence(
      uid: auth.uid!,
      userName: auth.userName,
      challenge: widget.activity,
      evidenceUrl: dataUri,
      description: _descCtrl.text,
      existingSubmissionId: existingId,
    );
    if (!mounted) return;
    if (ok) {
      setState(() {
        _imageBytes = null;
        _fileName = null;
      });
      _descCtrl.clear();
      showSnack(context, 'Evidence submitted! Waiting for admin approval.');
    } else {
      showSnack(
        context,
        context.read<ChallengeProvider>().errorMessage,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final challengeProv = context.watch<ChallengeProvider>();
    final completedIds = context.watch<ProgressProvider>().completedActivities;
    final status = challengeProv.statusFor(widget.activity.id, completedIds);
    final latest = challengeProv.latestFor(widget.activity.id);
    final isSubmitting = challengeProv.isSubmitting;

    final isApproved = status == SubmissionStatus.approved;
    final isPending = status == SubmissionStatus.pending;
    final isRejected = status == SubmissionStatus.rejected;
    final isInProgress = status == SubmissionStatus.inProgress;

    Color statusColor = AppColors.mutedText;
    if (isApproved) statusColor = AppColors.successGreen;
    if (isPending) statusColor = AppColors.warningAmber;
    if (isRejected) statusColor = AppColors.errorRed;
    if (isInProgress) statusColor = AppColors.oceanBlue;

    return Scaffold(
      appBar: AppBar(title: Text(widget.activity.category)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            children: [
              OceanImage(
                imageUrl: widget.activity.imageUrl,
                height: 220,
                width: double.infinity,
                borderRadius: BorderRadius.circular(24),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(
                      SubmissionStatus.label(status),
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                    backgroundColor: statusColor.withValues(alpha: 0.14),
                    side: BorderSide.none,
                  ),
                  Chip(
                    label: Text(widget.activity.duration),
                    backgroundColor: AppColors.lightMint,
                    side: BorderSide.none,
                  ),
                  Chip(
                    label: Text('+${widget.activity.points} pts'),
                    backgroundColor: AppColors.coralOrange.withValues(
                      alpha: 0.16,
                    ),
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                widget.activity.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 6),
              Text(
                widget.activity.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 14),
              OceanCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Instructions',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (int i = 0; i < widget.activity.steps.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: AppColors.turquoise.withValues(
                                alpha: 0.18,
                              ),
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.oceanBlue,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(child: Text(widget.activity.steps[i])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Status Banners
              if (isApproved)
                OceanCard(
                  color: AppColors.successGreen.withValues(alpha: 0.12),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: AppColors.successGreen,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Congratulations! Your challenge has been approved and you have earned your reward points.',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                )
              else if (isPending)
                OceanCard(
                  color: AppColors.warningAmber.withValues(alpha: 0.14),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.hourglass_top_rounded,
                        color: AppColors.warningAmber,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your evidence has been submitted and is waiting for admin approval.',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                if (isRejected && latest != null) ...[
                  OceanCard(
                    color: AppColors.errorRed.withValues(alpha: 0.12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Submission Rejected',
                          style: TextStyle(
                            color: AppColors.errorRed,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Your submission needs improvement. Please review the admin feedback and submit again.',
                        ),
                        if (latest.rejectionReason.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Reason: ${latest.rejectionReason}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                if (status == SubmissionStatus.notStarted) ...[
                  OutlinedButton.icon(
                    onPressed: isSubmitting ? null : _startChallenge,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start Challenge'),
                  ),
                  const SizedBox(height: 14),
                ],
                OceanCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Submit Photo Evidence',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.activity.evidenceInstructions,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      if (_imageBytes != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.memory(
                            _imageBytes!,
                            height: 200,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _fileName ?? 'Selected image',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                            TextButton(
                              onPressed:
                                  () => setState(() {
                                    _imageBytes = null;
                                    _fileName = null;
                                  }),
                              child: const Text(
                                'Remove',
                                style: TextStyle(color: AppColors.errorRed),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  isSubmitting
                                      ? null
                                      : () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Camera'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed:
                                  isSubmitting
                                      ? null
                                      : () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Gallery'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _descCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description / Reflection (optional)',
                          hintText: 'Briefly describe your activity...',
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (isSubmitting) ...[
                        const LinearProgressIndicator(
                          color: AppColors.turquoise,
                        ),
                        const SizedBox(height: 10),
                      ],
                      FilledButton.icon(
                        onPressed:
                            isSubmitting
                                ? null
                                : () => _submitEvidence(
                                  (isInProgress || isRejected)
                                      ? latest?.submissionId
                                      : null,
                                ),
                        icon: const Icon(Icons.cloud_upload_rounded),
                        label: Text(
                          isSubmitting
                              ? 'Uploading Evidence...'
                              : isRejected
                              ? 'Resubmit Evidence'
                              : 'Submit Evidence',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
