import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import 'ocean_widgets.dart';

/// Reusable image URL editor with live preview used in Admin CRUD forms.
/// Uses only built-in Flutter widgets (syllabus-compliant).
class AdminImageField extends StatefulWidget {
  final String label;
  final String initialUrl;
  final String storageFolder;
  final ValueChanged<String> onChanged;
  final bool optional;

  const AdminImageField({
    super.key,
    required this.label,
    required this.initialUrl,
    required this.storageFolder,
    required this.onChanged,
    this.optional = false,
  });

  @override
  State<AdminImageField> createState() => _AdminImageFieldState();
}

class _AdminImageFieldState extends State<AdminImageField> {
  late final TextEditingController _urlCtrl;

  @override
  void initState() {
    super.initState();
    _urlCtrl = TextEditingController(text: widget.initialUrl);
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUrl = _urlCtrl.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 8),
        if (currentUrl.isNotEmpty) ...[
          OceanImage(
            imageUrl: currentUrl,
            height: 150,
            width: double.infinity,
            borderRadius: BorderRadius.circular(16),
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _urlCtrl,
                decoration: InputDecoration(
                  labelText:
                      widget.optional ? 'Image URL (optional)' : 'Image URL',
                  hintText: 'https://... or assets/images/...',
                ),
                onChanged: (v) {
                  setState(() {});
                  widget.onChanged(v.trim());
                },
              ),
            ),
            if (widget.optional && currentUrl.isNotEmpty) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Remove image',
                onPressed: () {
                  setState(() => _urlCtrl.clear());
                  widget.onChanged('');
                },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.errorRed,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
