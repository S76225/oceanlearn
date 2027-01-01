import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/ocean_models.dart';
import '../../providers/content_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/admin_image_field.dart';
import '../../widgets/ocean_widgets.dart';

/// Admin Full CRUD screen for Quiz Questions with validation preventing
/// empty questions or duplicate answer options.
class ManageQuizScreen extends StatefulWidget {
  const ManageQuizScreen({super.key});

  @override
  State<ManageQuizScreen> createState() => _ManageQuizScreenState();
}

class _ManageQuizScreenState extends State<ManageQuizScreen> {
  final _service = FirebaseService();
  String _query = '';

  void _openEditor([QuizQuestion? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _QuizFormScreen(existing: existing)),
    );
  }

  Future<void> _delete(QuizQuestion q) async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Question?'),
            content: const Text(
              'Past quiz results will remain saved. Delete this question?',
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
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (yes != true) return;
    try {
      await _service.deleteQuizQuestion(q.id);
      if (mounted) showSnack(context, 'Question deleted.');
    } catch (e) {
      if (mounted) {
        showSnack(context, FirebaseService.friendlyError(e), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ContentProvider>().quizQuestions;
    final filtered =
        all
            .where(
              (q) =>
                  _query.isEmpty ||
                  q.question.toLowerCase().contains(_query) ||
                  q.category.toLowerCase().contains(_query),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Quiz Questions')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Question'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search questions...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 88),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final q = filtered[i];
                return OceanCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.category,
                              style: const TextStyle(
                                color: AppColors.oceanBlue,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              q.question,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              'Answer: ${q.options[q.answerIndex]}',
                              style: const TextStyle(
                                color: AppColors.successGreen,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openEditor(q),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                        ),
                        onPressed: () => _delete(q),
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

class _QuizFormScreen extends StatefulWidget {
  final QuizQuestion? existing;
  const _QuizFormScreen({this.existing});

  @override
  State<_QuizFormScreen> createState() => _QuizFormScreenState();
}

class _QuizFormScreenState extends State<_QuizFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = FirebaseService();

  late final String _id =
      widget.existing?.id ?? 'q_${DateTime.now().millisecondsSinceEpoch}';
  late final _qCtrl = TextEditingController(
    text: widget.existing?.question ?? '',
  );
  late final _catCtrl = TextEditingController(
    text: widget.existing?.category ?? 'Marine Ecosystems',
  );
  late final _optCtrls = List.generate(
    4,
    (i) => TextEditingController(
      text:
          (widget.existing != null && i < widget.existing!.options.length)
              ? widget.existing!.options[i]
              : '',
    ),
  );
  late final _expCtrl = TextEditingController(
    text: widget.existing?.explanation ?? '',
  );
  late int _answerIndex = widget.existing?.answerIndex ?? 0;
  late String _imageUrl = widget.existing?.imageUrl ?? '';
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final options = _optCtrls.map((c) => c.text.trim()).toList();
    if (options.toSet().length != 4) {
      showSnack(
        context,
        'All four answer options must be unique.',
        isError: true,
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await _service.saveQuizQuestion(
        QuizQuestion(
          id: _id,
          question: _qCtrl.text.trim(),
          category:
              _catCtrl.text.trim().isEmpty ? 'General' : _catCtrl.text.trim(),
          options: options,
          answerIndex: _answerIndex,
          explanation: _expCtrl.text.trim(),
          imageUrl: _imageUrl,
        ),
      );
      if (!mounted) return;
      showSnack(context, 'Quiz question saved!');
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
    _qCtrl.dispose();
    _catCtrl.dispose();
    for (final c in _optCtrls) {
      c.dispose();
    }
    _expCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Question' : 'Edit Question'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            TextFormField(
              controller: _qCtrl,
              maxLines: 3,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              decoration: const InputDecoration(labelText: 'Question Text'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _catCtrl,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < 4; i++) ...[
              TextFormField(
                controller: _optCtrls[i],
                validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
                decoration: InputDecoration(labelText: 'Option ${'ABCD'[i]}'),
              ),
              const SizedBox(height: 10),
            ],
            DropdownButtonFormField<int>(
              initialValue: _answerIndex,
              decoration: const InputDecoration(labelText: 'Correct Answer'),
              items: [
                for (int i = 0; i < 4; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text('Option ${'ABCD'[i]}'),
                  ),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _answerIndex = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _expCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Answer Explanation',
              ),
            ),
            const SizedBox(height: 14),
            AdminImageField(
              label: 'Optional Question Image',
              initialUrl: _imageUrl,
              storageFolder: 'quiz_images/$_id',
              optional: true,
              onChanged: (url) => _imageUrl = url,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_saving ? 'Saving...' : 'Save Question'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
