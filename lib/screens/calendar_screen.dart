import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/pet_models.dart';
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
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
                  if (index < firstWeekday - 1) return const SizedBox.shrink();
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
            child: Text(
              'Tidak ada jadwal khusus di tanggal ini. Yuk ajak main! 🐾',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.muted),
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
