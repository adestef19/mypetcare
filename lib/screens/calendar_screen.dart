import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/pet_models.dart';
import '../services/reminder_notification_service.dart';
import '../state/pet_store.dart';

class CalendarScreen extends StatefulWidget {
  final PetStore store;
  const CalendarScreen({super.key, required this.store});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int _selectedDay = DateTime.now().day;

  Color _typeColor(ReminderType t) {
    switch (t) {
      case ReminderType.medicine:
        return AppColors.medicine;
      case ReminderType.bath:
        return AppColors.bath;
      case ReminderType.health:
        return AppColors.health;
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstWeekday =
        DateTime(now.year, now.month, 1).weekday; // 1=Mon..7=Sun
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final pet = widget.store.currentPet;
    final dayEvents = pet.events.where((e) => e.day == _selectedDay).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEventDialog(context),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
        const Text('Kalender Perawatan',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        Text('Jadwal terpadu ${pet.name}',
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 14),
        AppCard(
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Sn',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                  Text('Sl',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                  Text('Rb',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                  Text('Km',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                  Text('Jm',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                  Text('Sb',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                  Text('Mg',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.muted)),
                ],
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 4,
                ),
                itemCount: (firstWeekday - 1) + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < firstWeekday - 1) {
                    return const SizedBox.shrink();
                  }
                  final day = index - (firstWeekday - 1) + 1;
                  final isSel = day == _selectedDay;
                  final evs = pet.events.where((e) => e.day == day).toList();

                  return InkWell(
                    onTap: () => setState(() => _selectedDay = day),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSel ? AppColors.primary : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$day',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: evs
                                .take(3)
                                .map((e) => Container(
                                      width: 5,
                                      height: 5,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 1),
                                      decoration: BoxDecoration(
                                          color: _typeColor(e.type),
                                          shape: BoxShape.circle),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const Divider(height: 22, color: AppColors.border),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendDot(color: AppColors.medicine, label: 'Obat'),
                  SizedBox(width: 14),
                  _LegendDot(color: AppColors.bath, label: 'Mandi'),
                  SizedBox(width: 14),
                  _LegendDot(color: AppColors.health, label: 'Kesehatan'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text('Agenda Tanggal $_selectedDay',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (dayEvents.isEmpty)
          const AppCard(
            color: Color(0xFFFAF7EC),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    'Tidak ada jadwal khusus di tanggal ini. Yuk ajak main!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                SizedBox(width: 6),
                Icon(Icons.pets_rounded, size: 15, color: AppColors.muted),
              ],
            ),
          )
        else
          ...dayEvents.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 5,
                        height: 34,
                        decoration: BoxDecoration(
                          color: _typeColor(e.type),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.title,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                            Text('Pukul ${e.time} WIB',
                                style: const TextStyle(
                                    fontSize: 12, color: AppColors.muted)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }

  void _showAddEventDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    var selectedType = ReminderType.health;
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
              Text('Tambah Agenda Tanggal $_selectedDay',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText: 'Nama Agenda Perawatan',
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
                        DropdownMenuItem(
                          value: ReminderType.health,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.medical_services_rounded,
                                  size: 18, color: AppColors.health),
                              SizedBox(width: 8),
                              Text('Kesehatan'),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (v) => setModalState(
                          () => selectedType = v ?? ReminderType.health),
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
                  'Simpan ke Kalender & Alarm Ponsel',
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
                          await widget.store.addCalendarEvent(
                            day: _selectedDay,
                            title: titleCtrl.text.trim(),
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
                                  'Agenda belum tersimpan: ${e.toString().replaceFirst('Exception: ', '')}',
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
                    : const Text('Simpan Agenda',
                        style: TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.muted)),
      ],
    );
  }
}
