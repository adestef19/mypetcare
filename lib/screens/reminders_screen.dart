import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/pet_models.dart';
import '../services/reminder_notification_service.dart';
import '../state/pet_store.dart';

class RemindersScreen extends StatefulWidget {
  final PetStore store;
  const RemindersScreen({super.key, required this.store});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  ReminderType? _filter;

  @override
  Widget build(BuildContext context) {
    final pet = widget.store.currentPet;
    final all = pet.reminders;
    final doneCount = all.where((r) => r.isDone).length;
    final progress = all.isEmpty ? 0.0 : doneCount / all.length;
    final items =
        _filter == null ? all : all.where((r) => r.type == _filter).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          const Text('Pengingat Perawatan',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          Text('Obat, vitamin & jadwal mandi ${pet.name}',
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(height: 14),

          // Progress Card
          AppCard(
            color: AppColors.primarySoft,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Progres Hari Ini',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                    Text('$doneCount/${all.length} Selesai',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w800)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    backgroundColor: Colors.white.withValues(alpha: 0.75),
                    valueColor: const AlwaysStoppedAnimation(AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip('Semua', null),
                const SizedBox(width: 8),
                _chip(
                  'Obat & Vitamin',
                  ReminderType.medicine,
                  icon: Icons.medication_rounded,
                  iconColor: AppColors.medicine,
                ),
                const SizedBox(width: 8),
                _chip(
                  'Jadwal Mandi',
                  ReminderType.bath,
                  icon: Icons.bathtub_rounded,
                  iconColor: const Color(0xFF0284C7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ...items.map((item) {
            final isBath = item.type == ReminderType.bath;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: InkWell(
                onTap: () => widget.store.toggleReminder(item.id),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: item.isDone
                        ? const Color(0xFFFAF7EC)
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isBath
                              ? const Color(0xFFE0F2FE)
                              : const Color(0xFFFFE4E6),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isBath
                              ? Icons.bathtub_rounded
                              : Icons.medication_rounded,
                          size: 22,
                          color: isBath
                              ? const Color(0xFF0284C7)
                              : AppColors.medicine,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.time,
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.muted)),
                            Text(
                              item.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                decoration: item.isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: item.isDone
                                    ? AppColors.muted
                                    : AppColors.ink,
                              ),
                            ),
                            Text(item.detail,
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: item.isDone
                              ? AppColors.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: item.isDone
                                ? AppColors.primary
                                : const Color(0xFFD6CDB4),
                            width: 2,
                          ),
                        ),
                        child: item.isDone
                            ? const Icon(Icons.check_rounded,
                                size: 16, color: AppColors.ink)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _chip(
    String label,
    ReminderType? type, {
    IconData? icon,
    Color? iconColor,
  }) {
    final active = _filter == type;
    return ChoiceChip(
      label: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: active ? AppColors.background : iconColor,
                ),
                const SizedBox(width: 6),
                Text(label),
              ],
            ),
      selected: active,
      onSelected: (_) => setState(() => _filter = type),
      selectedColor: AppColors.ink,
      backgroundColor: AppColors.surface,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: active ? AppColors.background : AppColors.ink,
      ),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      showCheckmark: false,
    );
  }

  void _showAddDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final detailCtrl = TextEditingController();
    var selectedType = ReminderType.medicine;
    var selectedTime = const TimeOfDay(hour: 9, minute: 0);
    var syncToCalendar = true;
    var isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
              20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Tambah Pengingat Baru',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama Obat / Jadwal Mandi',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detailCtrl,
                decoration: InputDecoration(
                  labelText: 'Catatan (dosis / shampoo)',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<ReminderType>(
                      initialValue: selectedType,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: ReminderType.medicine,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.medication_rounded,
                                  size: 18, color: AppColors.medicine),
                              SizedBox(width: 8),
                              Text('Obat/Vit'),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: ReminderType.bath,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.bathtub_rounded,
                                  size: 18, color: Color(0xFF0284C7)),
                              SizedBox(width: 8),
                              Text('Mandi'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(
                          () => selectedType = v ?? ReminderType.medicine),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showTimePicker(
                          context: ctx, initialTime: selectedTime);
                      if (picked != null) {
                        setModalState(() => selectedTime = picked);
                      }
                    },
                    icon: const Icon(Icons.access_time_rounded),
                    label: Text(
                      '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Sinkronkan ke Kalender & Alarm Ponsel',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
                subtitle: const Text(
                  'Notifikasi berbunyi tepat pada jam ditentukan',
                  style: TextStyle(fontSize: 11, color: AppColors.muted),
                ),
                value: syncToCalendar,
                onChanged: (v) => setModalState(() => syncToCalendar = v),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        if (titleCtrl.text.trim().isEmpty) return;
                        setModalState(() => isSaving = true);
                        try {
                          await ReminderNotificationService.instance
                              .requestAllPermissions();
                          await widget.store.addReminder(
                            title: titleCtrl.text.trim(),
                            detail: detailCtrl.text.trim().isEmpty
                                ? 'Jadwal Rutin'
                                : detailCtrl.text.trim(),
                            time:
                                '${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}',
                            type: selectedType,
                            syncToCalendar: syncToCalendar,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        } catch (e) {
                          if (ctx.mounted) {
                            setModalState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Pengingat belum tersimpan: ${e.toString().replaceFirst('Exception: ', '')}',
                                ),
                              ),
                            );
                          }
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                child: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan Pengingat',
                        style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
