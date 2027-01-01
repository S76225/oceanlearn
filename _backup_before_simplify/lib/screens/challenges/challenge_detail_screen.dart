import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../models/challenge_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/challenge_provider.dart';
import '../../providers/progress_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/ocean_widgets.dart';

/// Challenge detail screen with Start Challenge, camera/gallery photo evidence upload,
/// image preview, reflection note, and transparent Pending Review workflow.
class ChallengeDetailScreen extends StatefulWidget {
  final ChallengeModel challenge;
  const ChallengeDetailScreen({super.key, required this.challenge});

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  final _reflectionCtrl = TextEditingController();
  final _picker = ImagePicker();
  Uint8List? _selectedBytes;

  @override
  void dispose() {
    _reflectionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _selectedBytes = bytes);
    } catch (e) {
      if (mounted) {
        showOceanSnackBar(
          context,
          'Could not access camera/gallery on this device.',
          isError: true,
        );
      }
    }
  }

  Future<void> _startChallenge() async {
    final user = context.read<AuthProvider>().user;
    final userName = context.read<UserProvider>().displayName;
    if (user == null) return;
    final ok = await context.read<ChallengeProvider>().startChallenge(
      challenge: widget.challenge,
      userId: user.uid,
      userName: userName,
    );
    if (!mounted) return;
    if (ok) {
      showOceanSnackBar(
        context,
        'Challenge started! Upload your evidence when ready.',
      );
    } else {
      showOceanSnackBar(
        context,
        context.read<ChallengeProvider>().errorMessage,
        isError: true,
      );
    }
  }

  Future<void> _submitEvidence(String? existingId) async {
    final user = context.read<AuthProvider>().user;
    final userName = context.read<UserProvider>().displayName;
    if (user == null) return;

    if (_selectedBytes == null && _reflectionCtrl.text.trim().isEmpty) {
      showOceanSnackBar(
        context,
        'Please upload photo evidence or add a short reflection before submitting.',
        isError: true,
      );
      return;
    }

    final ok = await context.read<ChallengeProvider>().submitEvidence(
      challenge: widget.challenge,
      userId: user.uid,
      userName: userName,
      reflection: _reflectionCtrl.text,
      imageBytes: _selectedBytes,
      existingSubmissionId: existingId,
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _selectedBytes = null);
      _reflectionCtrl.clear();
      showOceanSnackBar(
        context,
        'Submitted! Your evidence is Pending Review by an admin.',
      );
    } else {
      showOceanSnackBar(
        context,
        context.read<ChallengeProvider>().errorMessage,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final challengeProv = context.watch<ChallengeProvider>();
    final completedIds =
        context.watch<ProgressProvider>().progress.completedActivities;
    final status = challengeProv.statusFor(widget.challenge.id, completedIds);
    final latest = challengeProv.latestSubmissionFor(widget.challenge.id);
    final isSubmitting = challengeProv.isSubmitting;
    final isCompleted = status == ChallengeStatus.completed;
    final isPending = status == ChallengeStatus.pendingReview;

    return Scaffold(
      appBar: AppBar(title: Text(widget.challenge.category)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
            children: [
              OceanImage(
                imageUrl: widget.challenge.imageUrl,
                height: 210,
                width: double.infinity,
                borderRadius: BorderRadius.circular(24),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _Tag(
                    status,
                    isCompleted
                        ? AppColors.successGreen
                        : isPending
                        ? AppColors.warningAmber
                        : status == ChallengeStatus.rejected
                        ? AppColors.errorRed
                        : AppColors.oceanBlue,
                  ),
                  _Tag(widget.challenge.difficulty, AppColors.mutedText),
                  _Tag(widget.challenge.duration, AppColors.turquoise),
                  _Tag(
                    '+${widget.challenge.points} pts',
                    AppColors.coralOrange,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                widget.challenge.title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                widget.challenge.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),

              OceanCard(
                color: AppColors.lightMint.withValues(alpha: 0.35),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ENVIRONMENTAL BENEFIT',
                      style: TextStyle(
                        color: AppColors.oceanBlue,
                        fontWeight: FontWeight.w800,
                        fontSize: 11.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(widget.challenge.environmentalBenefits),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              OceanCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Step-by-Step Instructions',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (int i = 0; i < widget.challenge.steps.length; i++)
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
                            Expanded(child: Text(widget.challenge.steps[i])),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Show admin feedback if rejected or approved
              if (latest != null && latest.adminFeedback.isNotEmpty) ...[
                OceanCard(
                  color: (isCompleted
                          ? AppColors.successGreen
                          : AppColors.errorRed)
                      .withValues(alpha: 0.12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCompleted
                            ? 'Admin Approval Note'
                            : 'Reviewer Feedback',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color:
                              isCompleted
                                  ? AppColors.successGreen
                                  : AppColors.errorRed,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(latest.adminFeedback),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Action Controls
              if (isCompleted)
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
                          'Challenge completed and approved! Reward points have been added to your account.',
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
                          'Your evidence is Pending Review. Uploaded photos are not automatically verified—points are granted after admin approval.',
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                if (status == ChallengeStatus.notStarted) ...[
                  OutlinedButton.icon(
                    onPressed: isSubmitting ? null : _startChallenge,
                    icon: const Icon(Icons.play_circle_outline_rounded),
                    label: const Text('Start Challenge'),
                  ),
                  const SizedBox(height: 16),
                ],
                OceanCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Upload Photo Evidence',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Photos are stored securely in Firebase Storage. Avoid capturing sensitive personal info or GPS location metadata.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      if (_selectedBytes != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.memory(
                            _selectedBytes!,
                            height: 190,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Camera'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Gallery'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _reflectionCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Reflection / Notes (optional)',
                          hintText: 'Share what you did and how it helped...',
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed:
                            isSubmitting
                                ? null
                                : () => _submitEvidence(
                                  latest?.status == ChallengeStatus.inProgress
                                      ? latest?.id
                                      : null,
                                ),
                        icon:
                            isSubmitting
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                                : const Icon(Icons.cloud_upload_rounded),
                        label: const Text('Submit for Review'),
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

class _Tag extends StatelessWidget {
  final String text;
  final Color color;
  const _Tag(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
