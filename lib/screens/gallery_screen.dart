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
        );
      }
      return kIsWeb
          ? Image.network(p.localPath!, fit: BoxFit.cover)
          : Image.file(File(p.localPath!), fit: BoxFit.cover);
    }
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

    final titleCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('Beri Judul Momen',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: TextField(
          controller: titleCtrl,
          decoration:
              const InputDecoration(hintText: 'Contoh: Jalan Sore di Taman'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.ink),
            onPressed: () {
              widget.store.addPhoto(
                title: titleCtrl.text.trim().isEmpty
                    ? 'Aktivitas Baru'
                    : titleCtrl.text.trim(),
                tag: 'Aktivitas',
                localPath: xfile.path,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
