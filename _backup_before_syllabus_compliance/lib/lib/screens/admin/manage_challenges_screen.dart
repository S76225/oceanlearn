import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/ocean_models.dart';
import '../../providers/content_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/admin_image_field.dart';
import '../../widgets/ocean_widgets.dart';

/// Admin Full CRUD screen for Conservation Challenges & configurable rewards.
class ManageChallengesScreen extends StatefulWidget {
  const ManageChallengesScreen({super.key});

  @override
  State<ManageChallengesScreen> createState() => _ManageChallengesScreenState();
}

class _ManageChallengesScreenState extends State<ManageChallengesScreen> {
  final _service = FirebaseService();

  void _openEditor([ConservationActivity? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ChallengeFormScreen(existing: existing),
      ),
    );
  }

  Future<void> _delete(ConservationActivity act) async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Challenge?'),
            content: Text('Delete "${act.title}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.errorRed,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (yes != true) return;
    try {
      await _service.deleteChallenge(act.id);
      if (mounted) showSnack(context, 'Challenge deleted.');
    } catch (e) {
      if (mounted) {
        showSnack(context, FirebaseService.friendlyError(e), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<ContentProvider>().activities;

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Challenges')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Challenge'),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 88),
        itemCount: list.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final a = list[i];
          return OceanCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                OceanImage(
                  imageUrl: a.imageUrl,
                  width: 68,
                  height: 68,
                  borderRadius: BorderRadius.circular(14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '+${a.points} pts • ${a.difficulty} • ${a.isActive ? "Active" : "Inactive"}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openEditor(a),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.errorRed,
                  ),
                  onPressed: () => _delete(a),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ChallengeFormScreen extends StatefulWidget {
  final ConservationActivity? existing;
  const _ChallengeFormScreen({this.existing});

  @override
  State<_ChallengeFormScreen> createState() => _ChallengeFormScreenState();
}

class _ChallengeFormScreenState extends State<_ChallengeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = FirebaseService();

  late final String _id =
      widget.existing?.id ??
      'activity_${DateTime.now().millisecondsSinceEpoch}';
  late final _titleCtrl = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final _catCtrl = TextEditingController(
    text: widget.existing?.category ?? 'Environment',
  );
  late final _descCtrl = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late final _benefitsCtrl = TextEditingController(
    text: widget.existing?.environmentalBenefits ?? '',
  );
  late final _evidenceCtrl = TextEditingController(
    text:
        widget.existing?.evidenceInstructions ??
        'Upload a clear photo showing your completed conservation action.',
  );
  late final _stepsCtrl = TextEditingController(
    text: (widget.existing?.steps ?? const []).join('\n'),
  );
  late final _durationCtrl = TextEditingController(
    text: widget.existing?.duration ?? '1 day',
  );
  late final _pointsCtrl = TextEditingController(
    text: (widget.existing?.points ?? 20).toString(),
  );
  late String _difficulty = widget.existing?.difficulty ?? 'Easy';
  late String _imageUrl = widget.existing?.imageUrl ?? '';
  late bool _isActive = widget.existing?.isActive ?? true;
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final steps =
          _stepsCtrl.text
              .split('\n')
              .map((s) => s.trim())
              .where((s) => s.isNotEmpty)
              .toList();
      await _service.saveChallenge(
        ConservationActivity(
          id: _id,
          title: _titleCtrl.text.trim(),
          category: _catCtrl.text.trim(),
          difficulty: _difficulty,
          duration: _durationCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          environmentalBenefits: _benefitsCtrl.text.trim(),
          evidenceInstructions: _evidenceCtrl.text.trim(),
          steps: steps,
          points: int.tryParse(_pointsCtrl.text.trim()) ?? 20,
          imageUrl: _imageUrl,
          isActive: _isActive,
        ),
      );
      if (!mounted) return;
      showSnack(context, 'Challenge saved!');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        showSnack(context, FirebaseService.friendlyError(e), isError: true);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _catCtrl.dispose();
    _descCtrl.dispose();
    _benefitsCtrl.dispose();
    _evidenceCtrl.dispose();
    _stepsCtrl.dispose();
    _durationCtrl.dispose();
    _pointsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existing == null ? 'Add Challenge' : 'Edit Challenge',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AdminImageField(
              label: 'Challenge Image',
              initialUrl: _imageUrl,
              storageFolder: 'challenge_images/$_id',
              onChanged: (url) => _imageUrl = url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleCtrl,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              decoration: const InputDecoration(labelText: 'Challenge Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catCtrl,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _difficulty,
                    decoration: const InputDecoration(labelText: 'Difficulty'),
                    items: [
                      for (final d in AppConstants.difficultyLevels)
                        DropdownMenuItem(value: d, child: Text(d)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _difficulty = v);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _pointsCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Reward Points',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _durationCtrl,
              decoration: const InputDecoration(
                labelText: 'Estimated Duration',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _benefitsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Environmental Benefits',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _evidenceCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Photo Evidence Instructions',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _stepsCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Instructions (one step per line)',
              ),
            ),
            SwitchListTile(
              title: const Text('Active (visible to users)'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_saving ? 'Saving...' : 'Save Challenge'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
