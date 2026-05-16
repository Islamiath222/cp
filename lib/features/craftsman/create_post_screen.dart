import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/services/providers.dart';
import '../../core/services/supabase_service.dart';
import '../../core/theme/app_theme.dart';


class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _descCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _imageLinkCtrl = TextEditingController();
  final _videoLinkCtrl = TextEditingController();

  final List<XFile> _xFiles = [];
  final List<File> _pickedFiles = [];
  final List<Uint8List> _webBytes = [];
  final List<String> _imageLinks = [];
  final List<String> _videoLinks = [];
  bool _posting = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    _titleCtrl.dispose();
    _imageLinkCtrl.dispose();
    _videoLinkCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final results = await picker.pickMultiImage(imageQuality: 85);
    if (results.isEmpty) return;
    for (final xfile in results) {
      if (_xFiles.length >= 10) break;
      if (kIsWeb) {
        final bytes = await xfile.readAsBytes();
        setState(() { _xFiles.add(xfile); _webBytes.add(bytes); });
      } else {
        setState(() { _xFiles.add(xfile); _pickedFiles.add(File(xfile.path)); });
      }
    }
  }

  Future<void> _pickFromCamera() async {
    if (_xFiles.length >= 10) return;
    final picker = ImagePicker();
    final result = await picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (result == null) return;
    if (kIsWeb) {
      final bytes = await result.readAsBytes();
      setState(() { _xFiles.add(result); _webBytes.add(bytes); });
    } else {
      setState(() { _xFiles.add(result); _pickedFiles.add(File(result.path)); });
    }
  }

  void _removeImage(int i) {
    setState(() {
      _xFiles.removeAt(i);
      if (kIsWeb) { _webBytes.removeAt(i); } else { _pickedFiles.removeAt(i); }
    });
  }

  void _addImageLink() {
    final url = _imageLinkCtrl.text.trim();
    if (url.isNotEmpty) setState(() { _imageLinks.add(url); _imageLinkCtrl.clear(); });
  }

  void _addVideoLink() {
    final url = _videoLinkCtrl.text.trim();
    if (url.isNotEmpty) setState(() { _videoLinks.add(url); _videoLinkCtrl.clear(); });
  }

  bool get _hasMedia => _xFiles.isNotEmpty || _imageLinks.isNotEmpty || _videoLinks.isNotEmpty;

  Future<void> _post() async {
    if (_titleCtrl.text.trim().isEmpty) { _snack('Please add a title'); return; }
    if (!_hasMedia) { _snack('Please add at least one photo, video, or link'); return; }

    setState(() => _posting = true);
    try {
     final uid = supabase.auth.currentUser?.id;
if (uid == null) return;
final user = await ref.read(currentUserProvider.future);
if (user == null) return;

final error = await ref.read(postServiceProvider).createPost(
  craftsmanId: uid,
  craftsmanName: user.name,
  craftsmanImage: user.photoUrl ?? '',
  craftType: user.services.isNotEmpty ? user.services.first : 'Other',
  title: _titleCtrl.text.trim(),
  caption: _descCtrl.text.trim(),
  latitude: 5.6037,
  longitude: -0.1870,
  address: user.locationName ?? 'Accra, Ghana',
  city: user.locationName ?? 'Accra',
  imageFiles: kIsWeb ? [] : _pickedFiles,
  webImageBytes: kIsWeb ? _webBytes : [],
);

      if (!mounted) return;
      if (error != null) {
        _snack('Failed: $error', isError: true);
      } else {
        _snack('Post published!');
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  void _snack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: isError ? Colors.red : Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Create Post',
            style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _posting ? null : _post,
              child: _posting
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(color: AppColors.pink, strokeWidth: 2))
                  : const Text('Post',
                      style: TextStyle(color: AppColors.pink, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Field(controller: _titleCtrl, hint: 'Title — e.g. "Bathroom tiling completed"', maxLines: 1),
          const SizedBox(height: 12),
          _Field(controller: _descCtrl, hint: 'Describe your work — materials, time, outcome...', maxLines: 5),
          const SizedBox(height: 20),

          // Media buttons
          Row(children: [
            Expanded(child: _MediaBtn(icon: Icons.photo_library_rounded, label: 'Add Photos', onTap: _pickFromGallery)),
            const SizedBox(width: 10),
            Expanded(child: _MediaBtn(icon: Icons.camera_alt_rounded, label: 'Camera', onTap: _pickFromCamera)),
          ]),

          // Previews
          if (_xFiles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${_xFiles.length}/10 files added',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                GestureDetector(
                  onTap: () => setState(() { _xFiles.clear(); _pickedFiles.clear(); _webBytes.clear(); }),
                  child: const Text('Clear all', style: TextStyle(color: AppColors.pink, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 110,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _xFiles.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => Stack(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: kIsWeb
                        ? Image.memory(_webBytes[i], width: 110, height: 110, fit: BoxFit.cover)
                        : Image.file(_pickedFiles[i], width: 110, height: 110, fit: BoxFit.cover),
                  ),
                  Positioned(
                    top: 4, right: 4,
                    child: GestureDetector(
                      onTap: () => _removeImage(i),
                      child: Container(
                        width: 22, height: 22,
                        decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 13, color: Colors.white),
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],

          const SizedBox(height: 16),

          _LinkRow(controller: _imageLinkCtrl, hint: 'Paste image URL (optional)', icon: Icons.image_rounded, onAdd: _addImageLink),
          ..._imageLinks.map((l) => _LinkChip(label: l, icon: Icons.image_rounded, onDelete: () => setState(() => _imageLinks.remove(l)))),

          const SizedBox(height: 10),

          _LinkRow(controller: _videoLinkCtrl, hint: 'Paste video URL — YouTube, Drive...', icon: Icons.videocam_rounded, onAdd: _addVideoLink),
          ..._videoLinks.map((l) => _LinkChip(label: l, icon: Icons.videocam_rounded, onDelete: () => setState(() => _videoLinks.remove(l)))),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _posting ? null : _post,
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.pink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
              child: _posting
                  ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : const Text('Publish Post',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
          ),

          const SizedBox(height: 12),
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.location_on_outlined, size: 14, color: AppColors.textTertiary),
            SizedBox(width: 4),
            Text('Visible to customers in your service area',
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12)),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  const _Field({required this.controller, required this.hint, required this.maxLines});

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: AppColors.textPrimary, fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.textTertiary),
          filled: true,
          fillColor: AppColors.surface1,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.pink)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      );
}

class _MediaBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MediaBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.pinkSoft,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.pink.withValues(alpha: 0.4)),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: AppColors.pink, size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: AppColors.pink, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}

class _LinkRow extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final VoidCallback onAdd;
  const _LinkRow({required this.controller, required this.hint, required this.icon, required this.onAdd});

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 12),
              prefixIcon: Icon(icon, color: AppColors.textTertiary, size: 18),
              filled: true,
              fillColor: AppColors.surface1,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.border)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onAdd,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.pink, borderRadius: BorderRadius.circular(10)),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ),
      ]);
}

class _LinkChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onDelete;
  const _LinkChip({required this.label, required this.icon, required this.onDelete});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(children: [
          Icon(icon, color: AppColors.pink, size: 14),
          const SizedBox(width: 8),
          Expanded(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12))),
          GestureDetector(onTap: onDelete, child: const Icon(Icons.close, color: Colors.red, size: 16)),
        ]),
      );
}
