import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/theme/app_theme.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: AppColors.black,
      appBar: AppBar(
        backgroundColor: AppColors.surface1,
        title: const Text('My Portfolio',
            style: TextStyle(
                color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
        actions: [
          TextButton.icon(
            onPressed: () => _showAddSheet(context, uid),
            icon: const Icon(Icons.add, color: AppColors.pink, size: 18),
            label: const Text('Add',
                style: TextStyle(
                    color: AppColors.pink, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('portfolio')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.pink));
          }

          final docs = snap.data?.docs ?? [];

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.photo_library_outlined,
                      size: 72, color: AppColors.textTertiary),
                  const SizedBox(height: 16),
                  const Text('Portfolio is empty',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 8),
                  const Text(
                      'Posts you create will appear here automatically',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () => _showAddSheet(context, uid),
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.pink),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Work'),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final data = docs[i].data() as Map<String, dynamic>;
              final id = docs[i].id;
              return _PortfolioCard(
                id: id,
                uid: uid,
                url: data['url'] ?? '',
                type: data['type'] ?? 'image',
                title: data['title'] ?? '',
              );
            },
          );
        },
      ),
    );
  }

  void _showAddSheet(BuildContext context, String uid) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface1,
      shape: const RoundedRectangleBorder(
          borderRadius:
              BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => _AddSheet(uid: uid),
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  final String id;
  final String uid;
  final String url;
  final String type;
  final String title;
  const _PortfolioCard(
      {required this.id,
      required this.uid,
      required this.url,
      required this.type,
      required this.title});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _confirmDelete(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(fit: StackFit.expand, children: [
          type == 'image' && url.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.cover,
                  placeholder: (_, _) =>
                      Container(color: AppColors.surface2),
                  errorWidget: (_, _, _) =>
                      Container(color: AppColors.surface2),
                )
              : Container(
                  color: AppColors.surface2,
                  child: const Center(
                      child: Icon(Icons.play_circle_outline,
                          color: AppColors.pink, size: 40)),
                ),
          if (title.isNotEmpty)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 6),
                color: Colors.black54,
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          Positioned(
            top: 6,
            right: 6,
            child: GestureDetector(
              onTap: () => _confirmDelete(context),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                    color: Colors.black54, shape: BoxShape.circle),
                child: const Icon(Icons.close,
                    size: 14, color: Colors.white),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface1,
        title: const Text('Delete?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text('Remove this from your portfolio?',
            style: TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('portfolio')
                  .doc(id)
                  .delete();
            },
            child: const Text('Delete',
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _AddSheet extends StatefulWidget {
  final String uid;
  const _AddSheet({required this.uid});

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  final _titleCtrl = TextEditingController();
  final _linkCtrl = TextEditingController();
  String _type = 'image';
  File? _file;
  bool _saving = false;

  Future<void> _pick() async {
    final picker = ImagePicker();
    if (_type == 'image') {
      final r = await picker.pickImage(
          source: ImageSource.gallery, imageQuality: 80);
      if (r != null) setState(() => _file = File(r.path));
    } else {
      final r = await picker.pickVideo(source: ImageSource.gallery);
      if (r != null) setState(() => _file = File(r.path));
    }
  }

  Future<void> _save() async {
    if (_titleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a title')));
      return;
    }

    setState(() => _saving = true);
    String? url;

    try {
      if (_file != null) {
        final ext = _file!.path.split('.').last;
        final ref = FirebaseStorage.instance.ref().child(
            'portfolio/${widget.uid}/${DateTime.now().millisecondsSinceEpoch}.$ext');
        await ref.putFile(_file!);
        url = await ref.getDownloadURL();
      } else if (_linkCtrl.text.trim().isNotEmpty) {
        url = _linkCtrl.text.trim();
      }

      if (url == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content:
                Text('Please upload a file or enter a URL')));
        setState(() => _saving = false);
        return;
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(widget.uid)
          .collection('portfolio')
          .add({
        'url': url,
        'type': _type,
        'title': _titleCtrl.text.trim(),
        'createdAt': Timestamp.now(),
      });

      if (mounted) Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20,
          MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Add to Portfolio',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),

        Row(children: [
          Expanded(
              child: _TypeBtn(
                  label: 'Image',
                  icon: Icons.image_rounded,
                  selected: _type == 'image',
                  onTap: () =>
                      setState(() { _type = 'image'; _file = null; }))),
          const SizedBox(width: 10),
          Expanded(
              child: _TypeBtn(
                  label: 'Video',
                  icon: Icons.videocam_rounded,
                  selected: _type == 'video',
                  onTap: () =>
                      setState(() { _type = 'video'; _file = null; }))),
        ]),
        const SizedBox(height: 14),

        TextField(
          controller: _titleCtrl,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Title *',
            hintStyle: TextStyle(color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.surface2,
          ),
        ),
        const SizedBox(height: 10),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _pick,
            icon: const Icon(Icons.upload_rounded, color: AppColors.pink),
            label: Text(
              _file != null ? 'File selected ✓' : 'Upload from Device',
              style: const TextStyle(color: AppColors.pink),
            ),
            style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.pink)),
          ),
        ),
        const SizedBox(height: 8),

        const Row(children: [
          Expanded(child: Divider(color: AppColors.border)),
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Text('or',
                  style: TextStyle(color: AppColors.textTertiary))),
          Expanded(child: Divider(color: AppColors.border)),
        ]),
        const SizedBox(height: 8),

        TextField(
          controller: _linkCtrl,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Paste URL',
            hintStyle: TextStyle(color: AppColors.textTertiary),
            prefixIcon:
                Icon(Icons.link, color: AppColors.textTertiary),
            filled: true,
            fillColor: AppColors.surface2,
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.pink),
            child: _saving
                ? const CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2)
                : const Text('Add to Portfolio',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700)),
          ),
        ),
      ]),
    );
  }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _TypeBtn(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.pink : AppColors.surface2,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color:
                    selected ? AppColors.pink : AppColors.border),
          ),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon,
                color: selected
                    ? Colors.white
                    : AppColors.textSecondary,
                size: 16),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}
