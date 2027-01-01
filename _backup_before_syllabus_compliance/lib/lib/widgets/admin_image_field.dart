import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_theme.dart';
import '../services/firebase_service.dart';
import 'ocean_widgets.dart';

/// Reusable image upload & URL editor used in Admin CRUD forms.
/// Uploads raw bytes via Firebase Storage so it works on both Android & Web.
class AdminImageField extends StatefulWidget {
  final String label;
  final String initialUrl;
  final String storageFolder; // e.g. 'lesson_images/lesson1'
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
  final _service = FirebaseService();
  final _picker = ImagePicker();
  late final TextEditingController _urlCtrl;
  bool _uploading = false;
  Uint8List? _previewBytes;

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

  Future<void> _pickAndUpload() async {
    try {
      final XFile? file = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        imageQuality: 82,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (bytes.length > 5 * 1024 * 1024) {
        if (mounted) {
          showSnack(context, 'Image must be smaller than 5 MB.', isError: true);
        }
        return;
      }

      setState(() {
        _uploading = true;
        _previewBytes = bytes;
      });
      final name = 'img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url = await _service.uploadPublicImage(
        storagePath: '${widget.storageFolder}/$name',
        bytes: bytes,
      );
      if (!mounted) return;
      setState(() {
        _urlCtrl.text = url;
        _uploading = false;
      });
      widget.onChanged(url);
      showSnack(context, 'Image uploaded successfully!');
    } catch (e) {
      if (mounted) {
        setState(() => _uploading = false);
        showSnack(context, FirebaseService.friendlyError(e), isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        ),
        const SizedBox(height: 8),
        if (_previewBytes != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.memory(_previewBytes!, height: 150, fit: BoxFit.cover),
          )
        else if (_urlCtrl.text.trim().isNotEmpty)
          OceanImage(
            imageUrl: _urlCtrl.text.trim(),
            height: 150,
            width: double.infinity,
            borderRadius: BorderRadius.circular(16),
          ),
        if (_uploading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(color: AppColors.turquoise),
        ],
        const SizedBox(height: 8),
        TextFormField(
          controller: _urlCtrl,
          decoration: InputDecoration(
            labelText: widget.optional ? 'Image URL (optional)' : 'Image URL',
            hintText: 'https://...',
          ),
          onChanged: (v) {
            setState(() => _previewBytes = null);
            widget.onChanged(v.trim());
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _uploading ? null : _pickAndUpload,
                icon: const Icon(Icons.upload_rounded, size: 18),
                label: Text(_uploading ? 'Uploading...' : 'Upload Image'),
              ),
            ),
            if (widget.optional && _urlCtrl.text.isNotEmpty) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Remove image',
                onPressed: () {
                  setState(() {
                    _urlCtrl.clear();
                    _previewBytes = null;
                  });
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
