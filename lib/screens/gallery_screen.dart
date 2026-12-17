import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/app_theme.dart';
import '../models/pet_models.dart';
import '../services/api_service.dart';
import '../state/pet_store.dart';

class GalleryScreen extends StatefulWidget {
  final PetStore store;
  const GalleryScreen({super.key, required this.store});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _selectedTag = 'Semua';

  @override
  Widget build(BuildContext context) {
    final pet = widget.store.currentPet;
    final tags = ['Semua', ...pet.photos.map((p) => p.tag).toSet()];
    final photos = _selectedTag == 'Semua'
        ? pet.photos
        : pet.photos.where((p) => p.tag == _selectedTag).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _pickAndSavePhoto(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        icon: const Icon(Icons.camera_alt_rounded),
        label:
            const Text('Foto', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          const Text('Galeri Aktivitas',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text('Momen harian bersama ${pet.name}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: tags.map((tag) {
                final active = tag == _selectedTag;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(tag),
                    selected: active,
                    onSelected: (_) => setState(() => _selectedTag = tag),
                    selectedColor: AppColors.ink,
                    backgroundColor: AppColors.surface,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: active ? AppColors.background : AppColors.ink,
                    ),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999)),
                    showCheckmark: false,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: photos.length,
            itemBuilder: (context, index) => _photoCard(context, photos[index]),
          ),
        ],
      ),
    );
  }

  Widget _photoCard(BuildContext context, ActivityPhoto p) {
    return GestureDetector(
      onTap: () => showDialog(
        context: context,
        builder: (_) => Dialog(
          backgroundColor: AppColors.background,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                      height: 220,
                      width: double.infinity,
                      child: _photoVisual(p, iconSize: 64)),
                ),
                const SizedBox(height: 12),
                Text(p.title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
                Text('#${p.tag} • ${p.dateLabel}',
                    style:
                        const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _photoVisual(p),
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Material(
                      color: AppColors.background.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: PopupMenuButton<String>(
                        padding: EdgeInsets.zero,
                        iconSize: 20,
                        tooltip: 'Kelola foto',
                        onSelected: (action) {
                          if (action == 'edit') _editPhoto(context, p);
                          if (action == 'delete') _confirmDelete(context, p);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'edit',
                            child: ListTile(
                              dense: true,
                              leading: Icon(Icons.edit_rounded),
                              title: Text('Edit judul/tanggal'),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: ListTile(
                              dense: true,
                              leading: Icon(Icons.delete_outline_rounded,
                                  color: AppColors.medicine),
                              title: Text('Hapus foto'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.background.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(p.dateLabel,
                          style: const TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w800)),
                  Text('#${p.tag}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoVisual(ActivityPhoto p, {double iconSize = 44}) {
    if (p.localPath != null) {
      if (p.localPath!.startsWith('/uploads')) {
        return Image.network(
          '${ApiService.baseUrl}${p.localPath!}',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imagePlaceholder(p, iconSize),
        );
      }
      return kIsWeb
          ? Image.network(p.localPath!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imagePlaceholder(p, iconSize))
          : Image.file(File(p.localPath!),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _imagePlaceholder(p, iconSize));
    }
    return _imagePlaceholder(p, iconSize);
  }

  Widget _imagePlaceholder(ActivityPhoto p, double iconSize) {
    return Container(
      color: p.bgColor,
      alignment: Alignment.center,
      child: Icon(
        p.icon,
        size: iconSize,
        color: AppColors.ink.withValues(alpha: 0.78),
      ),
    );
  }

  Future<void> _pickAndSavePhoto(BuildContext context) async {
    final picker = ImagePicker();
    final xfile =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (xfile == null || !context.mounted) return;

    final imageBytes = await xfile.readAsBytes();
    if (!context.mounted) return;

    final titleCtrl = TextEditingController();
    final tagCtrl = TextEditingController(text: 'Aktivitas');
    var capturedAt = DateTime.now();
    var isSaving = false;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
                backgroundColor: AppColors.background,
                title: const Text('Tambah Foto Galeri',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                content: SingleChildScrollView(
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: SizedBox(
                        height: 150,
                        width: double.infinity,
                        child: kIsWeb
                            ? Image.network(xfile.path, fit: BoxFit.cover)
                            : Image.file(File(xfile.path), fit: BoxFit.cover),
                      ),
                    ),
                    TextField(
                      controller: titleCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Judul / caption'),
                    ),
                    TextField(
                      controller: tagCtrl,
                      decoration: const InputDecoration(labelText: 'Kategori'),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: capturedAt,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setDialogState(() => capturedAt = picked);
                        }
                      },
                      icon: const Icon(Icons.calendar_month_rounded),
                      label: Text(_formatDate(capturedAt)),
                    ),
                  ]),
                ),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Batal')),
                  FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.ink),
                    onPressed: isSaving
                        ? null
                        : () async {
                            setDialogState(() => isSaving = true);
                            try {
                              await widget.store.addPhoto(
                                title: titleCtrl.text.trim().isEmpty
                                    ? 'Aktivitas Baru'
                                    : titleCtrl.text.trim(),
                                tag: tagCtrl.text.trim().isEmpty
                                    ? 'Aktivitas'
                                    : tagCtrl.text.trim(),
                                capturedAt: capturedAt,
                                localPath: xfile.path,
                                imageBytes: imageBytes,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                            } catch (e) {
                              if (ctx.mounted) {
                                setDialogState(() => isSaving = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          'Foto belum tersimpan: ${e.toString().replaceFirst('Exception: ', '')}')),
                                );
                              }
                            }
                          },
                    child: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Simpan'),
                  ),
                ],
              )),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _editPhoto(BuildContext context, ActivityPhoto photo) async {
    final titleCtrl = TextEditingController(text: photo.title);
    final tagCtrl = TextEditingController(text: photo.tag);
    var capturedAt = photo.capturedAt ?? DateTime.now();
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) => AlertDialog(
                title: const Text('Edit Foto'),
                content: Column(mainAxisSize: MainAxisSize.min, children: [
                  TextField(
                      controller: titleCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Judul / caption')),
                  TextField(
                      controller: tagCtrl,
                      decoration: const InputDecoration(labelText: 'Kategori')),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                          context: ctx,
                          initialDate: capturedAt,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now());
                      if (picked != null) {
                        setDialogState(() => capturedAt = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_month_rounded),
                    label: Text(_formatDate(capturedAt)),
                  ),
                ]),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Batal')),
                  FilledButton(
                    onPressed: () async {
                      try {
                        await widget.store.updatePhoto(
                          id: photo.id,
                          title: titleCtrl.text.trim().isEmpty
                              ? photo.title
                              : titleCtrl.text.trim(),
                          tag: tagCtrl.text.trim().isEmpty
                              ? photo.tag
                              : tagCtrl.text.trim(),
                          capturedAt: capturedAt,
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      } catch (e) {
                        if (ctx.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                              content: Text(
                                  'Perubahan belum tersimpan: ${e.toString().replaceFirst('Exception: ', '')}')));
                        }
                      }
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              )),
    );
  }

  Future<void> _confirmDelete(BuildContext context, ActivityPhoto photo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus foto?'),
        content: Text('Foto "${photo.title}" akan dihapus dari galeri.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await widget.store.deletePhoto(photo.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(
                'Foto belum terhapus: ${e.toString().replaceFirst('Exception: ', '')}')));
      }
    }
  }
}
