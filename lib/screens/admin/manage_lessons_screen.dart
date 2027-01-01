import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/ocean_models.dart';
import '../../providers/content_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/admin_image_field.dart';
import '../../widgets/ocean_widgets.dart';
import '../lesson_detail_screen.dart';

/// Admin Full CRUD screen for Educational Lessons with multi-section editing,
/// image upload, publish/unpublish toggle, and live preview.
class ManageLessonsScreen extends StatefulWidget {
  const ManageLessonsScreen({super.key});

  @override
  State<ManageLessonsScreen> createState() => _ManageLessonsScreenState();
}

class _ManageLessonsScreenState extends State<ManageLessonsScreen> {
  final _service = FirebaseService();
  String _query = '';
  String _category = 'All';

  void _openEditor([Lesson? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _LessonFormScreen(existing: existing)),
    );
  }

  Future<void> _deleteLesson(Lesson lesson) async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Lesson?'),
            content: Text('Delete "${lesson.title}" permanently?'),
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
      await _service.deleteLesson(lesson.id);
      if (mounted) showSnack(context, 'Lesson deleted.');
    } catch (e) {
      if (mounted) {
        showSnack(context, FirebaseService.friendlyError(e), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ContentProvider>().lessons;
    final filtered =
        all.where((l) {
          final catOk = _category == 'All' || l.category == _category;
          final qOk =
              _query.isEmpty ||
              l.title.toLowerCase().contains(_query) ||
              l.category.toLowerCase().contains(_query);
          return catOk && qOk;
        }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Lessons')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Lesson'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search lessons...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: AppConstants.learningCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = AppConstants.learningCategories[i];
                return ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 88),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final l = filtered[i];
                return OceanCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      OceanImage(
                        imageUrl: l.imageUrl,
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
                              l.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${l.category} • +${l.points} pts • ${l.isPublished ? "Published" : "Draft"}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit',
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openEditor(l),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                        ),
                        onPressed: () => _deleteLesson(l),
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

class _LessonFormScreen extends StatefulWidget {
  final Lesson? existing;
  const _LessonFormScreen({this.existing});

  @override
  State<_LessonFormScreen> createState() => _LessonFormScreenState();
}

class _LessonFormScreenState extends State<_LessonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = FirebaseService();

  late final String _lessonId =
      widget.existing?.id ?? 'lesson_${DateTime.now().millisecondsSinceEpoch}';
  late final TextEditingController _titleCtrl = TextEditingController(
    text: widget.existing?.title ?? '',
  );
  late final TextEditingController _descCtrl = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late final TextEditingController _introCtrl = TextEditingController(
    text: widget.existing?.introduction ?? '',
  );
  late final TextEditingController _factsCtrl = TextEditingController(
    text: (widget.existing?.interestingFacts ?? const []).join('\n'),
  );
  late final TextEditingController _takeawaysCtrl = TextEditingController(
    text: (widget.existing?.keyTakeaways ?? const []).join('\n'),
  );
  late final TextEditingController _refsCtrl = TextEditingController(
    text: (widget.existing?.references ?? const []).join('\n'),
  );
  late final TextEditingController _durationCtrl = TextEditingController(
    text: widget.existing?.duration ?? '6 min',
  );
  late final TextEditingController _pointsCtrl = TextEditingController(
    text: (widget.existing?.points ?? 10).toString(),
  );

  late String _category =
      widget.existing?.category ?? AppConstants.learningCategories[1];
  late String _coverUrl = widget.existing?.imageUrl ?? '';
  late bool _isPublished = widget.existing?.isPublished ?? true;
  late final List<_SectionDraft> _sections =
      (widget.existing?.sections.isNotEmpty ?? false)
          ? widget.existing!.sections
              .map(
                (s) => _SectionDraft(
                  heading: s.heading,
                  body: s.body,
                  imageUrl: s.imageUrl,
                ),
              )
              .toList()
          : [
            _SectionDraft(
              heading: 'Main Content',
              body: widget.existing?.content ?? '',
            ),
          ];

  bool _saving = false;

  Lesson _buildLesson() {
    List<String> lines(String text) =>
        text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    return Lesson(
      id: _lessonId,
      title: _titleCtrl.text.trim(),
      category: _category,
      duration:
          _durationCtrl.text.trim().isEmpty
              ? '6 min'
              : _durationCtrl.text.trim(),
      points: int.tryParse(_pointsCtrl.text.trim()) ?? 10,
      imageUrl: _coverUrl,
      description: _descCtrl.text.trim(),
      introduction: _introCtrl.text.trim(),
      sections:
          _sections
              .map(
                (s) => LessonSection(
                  heading: s.headingCtrl.text.trim(),
                  body: s.bodyCtrl.text.trim(),
                  imageUrl: s.imageCtrl.text.trim(),
                ),
              )
              .where((s) => s.heading.isNotEmpty || s.body.isNotEmpty)
              .toList(),
      interestingFacts: lines(_factsCtrl.text),
      keyTakeaways: lines(_takeawaysCtrl.text),
      references: lines(_refsCtrl.text),
      isPublished: _isPublished,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _service.saveLesson(_buildLesson(), isNew: widget.existing == null);
      if (!mounted) return;
      showSnack(context, 'Lesson saved successfully!');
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
    _descCtrl.dispose();
    _introCtrl.dispose();
    _factsCtrl.dispose();
    _takeawaysCtrl.dispose();
    _refsCtrl.dispose();
    _durationCtrl.dispose();
    _pointsCtrl.dispose();
    for (final s in _sections) {
      s.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = AppConstants.learningCategories.skip(1).toList();
    if (!cats.contains(_category)) cats.add(_category);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Lesson' : 'Edit Lesson'),
        actions: [
          IconButton(
            tooltip: 'Preview Lesson',
            icon: const Icon(Icons.preview_rounded),
            onPressed:
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LessonDetailScreen(lesson: _buildLesson()),
                  ),
                ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AdminImageField(
              label: 'Cover Image',
              initialUrl: _coverUrl,
              storageFolder: 'lesson_images/$_lessonId',
              onChanged: (url) => _coverUrl = url,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              validator:
                  (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter a lesson title.' : null,
              decoration: const InputDecoration(labelText: 'Lesson Title'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in cats)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Short Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _introCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Introduction'),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Content Sections',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
                TextButton.icon(
                  onPressed:
                      () => setState(() => _sections.add(_SectionDraft())),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Section'),
                ),
              ],
            ),
            for (int i = 0; i < _sections.length; i++) ...[
              OceanCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Section ${i + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        if (_sections.length > 1)
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.errorRed,
                            ),
                            onPressed:
                                () => setState(() {
                                  _sections[i].dispose();
                                  _sections.removeAt(i);
                                }),
                          ),
                      ],
                    ),
                    TextFormField(
                      controller: _sections[i].headingCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Section Heading',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _sections[i].bodyCtrl,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Paragraph Content',
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _sections[i].imageCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Optional Section Image URL',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            TextFormField(
              controller: _factsCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Interesting Facts (one per line)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _takeawaysCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Key Takeaways (one per line)',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _refsCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'References (one per line)',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _durationCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Reading Duration',
                    ),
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
            const SizedBox(height: 10),
            SwitchListTile(
              title: const Text('Published (visible to users)'),
              value: _isPublished,
              onChanged: (v) => setState(() => _isPublished = v),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_saving ? 'Saving...' : 'Save Lesson'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SectionDraft {
  final TextEditingController headingCtrl;
  final TextEditingController bodyCtrl;
  final TextEditingController imageCtrl;

  _SectionDraft({String heading = '', String body = '', String imageUrl = ''})
    : headingCtrl = TextEditingController(text: heading),
      bodyCtrl = TextEditingController(text: body),
      imageCtrl = TextEditingController(text: imageUrl);

  void dispose() {
    headingCtrl.dispose();
    bodyCtrl.dispose();
    imageCtrl.dispose();
  }
}
