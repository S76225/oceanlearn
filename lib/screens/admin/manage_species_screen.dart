import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_theme.dart';
import '../../models/ocean_models.dart';
import '../../providers/content_provider.dart';
import '../../services/firebase_service.dart';
import '../../widgets/admin_image_field.dart';
import '../../widgets/ocean_widgets.dart';

/// Admin Full CRUD screen for Marine Species.
class ManageSpeciesScreen extends StatefulWidget {
  const ManageSpeciesScreen({super.key});

  @override
  State<ManageSpeciesScreen> createState() => _ManageSpeciesScreenState();
}

class _ManageSpeciesScreenState extends State<ManageSpeciesScreen> {
  final _service = FirebaseService();
  String _query = '';

  void _openEditor([Species? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _SpeciesFormScreen(existing: existing)),
    );
  }

  Future<void> _delete(Species sp) async {
    final yes = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Delete Species?'),
            content: Text('Delete "${sp.name}" permanently?'),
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
      await _service.deleteSpecies(sp.id);
      if (mounted) showSnack(context, 'Species deleted.');
    } catch (e) {
      if (mounted) {
        showSnack(context, FirebaseService.friendlyError(e), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ContentProvider>().species;
    final filtered =
        all
            .where(
              (s) =>
                  _query.isEmpty ||
                  s.name.toLowerCase().contains(_query) ||
                  s.scientificName.toLowerCase().contains(_query),
            )
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Marine Species')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.coralOrange,
        foregroundColor: Colors.white,
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Species'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                hintText: 'Search species...',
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
                final s = filtered[i];
                return OceanCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      OceanImage(
                        imageUrl: s.imageUrl,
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
                              s.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${s.category} • ${s.status}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _openEditor(s),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.errorRed,
                        ),
                        onPressed: () => _delete(s),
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

class _SpeciesFormScreen extends StatefulWidget {
  final Species? existing;
  const _SpeciesFormScreen({this.existing});

  @override
  State<_SpeciesFormScreen> createState() => _SpeciesFormScreenState();
}

class _SpeciesFormScreenState extends State<_SpeciesFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = FirebaseService();

  late final String _id =
      widget.existing?.id ?? 'species_${DateTime.now().millisecondsSinceEpoch}';
  late final _nameCtrl = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final _sciCtrl = TextEditingController(
    text: widget.existing?.scientificName ?? '',
  );
  late final _habitatCtrl = TextEditingController(
    text: widget.existing?.habitat ?? '',
  );
  late final _dietCtrl = TextEditingController(
    text: widget.existing?.diet ?? '',
  );
  late final _distCtrl = TextEditingController(
    text: widget.existing?.distribution ?? '',
  );
  late final _descCtrl = TextEditingController(
    text: widget.existing?.description ?? '',
  );
  late final _threatsCtrl = TextEditingController(
    text: widget.existing?.threats ?? '',
  );
  late final _methodsCtrl = TextEditingController(
    text: widget.existing?.conservationMethods ?? '',
  );
  late final _factCtrl = TextEditingController(
    text: widget.existing?.fact ?? '',
  );
  late final _sourceCtrl = TextEditingController(
    text: widget.existing?.sourceReference ?? 'IUCN Red List / NOAA',
  );

  late String _category = widget.existing?.category ?? 'Fish';
  late String _status = widget.existing?.status ?? 'Least Concern';
  late String _imageUrl = widget.existing?.imageUrl ?? '';
  late bool _inMalaysia = widget.existing?.foundInMalaysia ?? false;
  bool _saving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _service.saveSpecies(
        Species(
          id: _id,
          name: _nameCtrl.text.trim(),
          scientificName: _sciCtrl.text.trim(),
          category: _category,
          status: _status,
          habitat: _habitatCtrl.text.trim(),
          diet: _dietCtrl.text.trim(),
          distribution: _distCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          threats: _threatsCtrl.text.trim(),
          conservationMethods: _methodsCtrl.text.trim(),
          fact: _factCtrl.text.trim(),
          sourceReference: _sourceCtrl.text.trim(),
          imageUrl: _imageUrl,
          foundInMalaysia: _inMalaysia,
        ),
      );
      if (!mounted) return;
      showSnack(context, 'Species saved!');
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
    _nameCtrl.dispose();
    _sciCtrl.dispose();
    _habitatCtrl.dispose();
    _dietCtrl.dispose();
    _distCtrl.dispose();
    _descCtrl.dispose();
    _threatsCtrl.dispose();
    _methodsCtrl.dispose();
    _factCtrl.dispose();
    _sourceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cats = AppConstants.speciesCategories.skip(1).toList();
    if (!cats.contains(_category)) cats.add(_category);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Species' : 'Edit Species'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            AdminImageField(
              label: 'Species Image',
              initialUrl: _imageUrl,
              storageFolder: 'species_images/$_id',
              onChanged: (url) => _imageUrl = url,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameCtrl,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
              decoration: const InputDecoration(labelText: 'Common Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sciCtrl,
              decoration: const InputDecoration(labelText: 'Scientific Name'),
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
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Conservation Status',
              ),
              items: [
                for (final s in AppConstants.conservationStatuses)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _status = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _habitatCtrl,
              decoration: const InputDecoration(labelText: 'Habitat'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dietCtrl,
              decoration: const InputDecoration(labelText: 'Diet'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _distCtrl,
              decoration: const InputDecoration(labelText: 'Distribution'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _threatsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Environmental Threats',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _methodsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Conservation Methods',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _factCtrl,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Interesting Fact'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _sourceCtrl,
              decoration: const InputDecoration(
                labelText: 'Information Source',
              ),
            ),
            SwitchListTile(
              title: const Text('Found in Malaysia'),
              value: _inMalaysia,
              onChanged: (v) => setState(() => _inMalaysia = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: Text(_saving ? 'Saving...' : 'Save Species'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
