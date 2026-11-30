import 'package:flutter/material.dart';
import '../models/pet_models.dart';

class PetStore extends ChangeNotifier {
  int _activeIndex = 0;

  final List<PetProfile> pets = [
    PetProfile(
      id: 'mochi',
      name: 'Mochi',
      breed: 'Golden Retriever • 2 Thn',
      emoji: '🐶',
      targetWeight: '17–20 kg',
      weights: [
        const WeightRecord(label: 'Jul', kg: 17.2),
        const WeightRecord(label: 'Agu', kg: 17.6),
        const WeightRecord(label: 'Sep', kg: 17.9),
        const WeightRecord(label: 'Okt', kg: 18.1),
        const WeightRecord(label: 'Nov', kg: 18.3),
        const WeightRecord(label: 'Des', kg: 18.4),
      ],
      reminders: [
        ReminderItem(
          id: 'r1',
          title: 'Vitamin Minyak Ikan',
          detail: '1 kapsul • Setiap Pagi',
          time: '08:00',
          type: ReminderType.medicine,
          isDone: true,
        ),
        ReminderItem(
          id: 'r2',
          title: 'Mandi Busa Anti-Kutu',
          detail: 'Shampoo Oatmeal',
          time: '10:30',
          type: ReminderType.bath,
        ),
        ReminderItem(
          id: 'r3',
          title: 'Obat Cacing Bulanan',
          detail: '1/2 tablet sesudah makan',
          time: '19:00',
          type: ReminderType.medicine,
        ),
      ],
      events: const [
        CalendarEvent(
            day: 1,
            title: 'Vitamin & Mandi Rutin',
            time: '08:00',
            type: ReminderType.medicine),
        CalendarEvent(
            day: 5,
            title: 'Cek Berat Badan Mingguan',
            time: '09:00',
            type: ReminderType.health),
        CalendarEvent(
            day: 12,
            title: 'Vaksin Booster Tahunan',
            time: '14:00',
            type: ReminderType.health),
        CalendarEvent(
            day: 18,
            title: 'Mandi Busa & Potong Kuku',
            time: '10:00',
            type: ReminderType.bath),
      ],
      photos: [
        const ActivityPhoto(
          id: 'p1',
          title: 'Lari Pagi di Taman',
          tag: 'Aktivitas',
          dateLabel: '1 Des',
          bgColor: Color(0xFFFEF08A),
          emoji: '🐾',
        ),
        const ActivityPhoto(
          id: 'p2',
          title: 'Mandi Busa Wangi',
          tag: 'Jadwal Mandi',
          dateLabel: '29 Nov',
          bgColor: Color(0xFFBAE6FD),
          emoji: '🫧',
        ),
        const ActivityPhoto(
          id: 'p3',
          title: 'Cemilan Sehat',
          tag: 'Kesehatan',
          dateLabel: '27 Nov',
          bgColor: Color(0xFFBBF7D0),
          emoji: '🦴',
        ),
      ],
    ),
    PetProfile(
      id: 'neko',
      name: 'Neko',
      breed: 'Scottish Fold • 1.5 Thn',
      emoji: '🐱',
      targetWeight: '3.8–4.8 kg',
      weights: [
        const WeightRecord(label: 'Jul', kg: 3.9),
        const WeightRecord(label: 'Agu', kg: 4.0),
        const WeightRecord(label: 'Sep', kg: 4.1),
        const WeightRecord(label: 'Okt', kg: 4.1),
        const WeightRecord(label: 'Nov', kg: 4.2),
        const WeightRecord(label: 'Des', kg: 4.3),
      ],
      reminders: [
        ReminderItem(
          id: 'n1',
          title: 'Paste Anti-Hairball',
          detail: '2 cm gel • Pagi',
          time: '07:30',
          type: ReminderType.medicine,
          isDone: true,
        ),
        ReminderItem(
          id: 'n2',
          title: 'Dry Shampoo & Sisir Bulu',
          detail: 'Grooming Ringan',
          time: '11:00',
          type: ReminderType.bath,
        ),
      ],
      events: const [
        CalendarEvent(
            day: 2,
            title: 'Grooming & Sisir Bulu',
            time: '11:00',
            type: ReminderType.bath),
        CalendarEvent(
            day: 14,
            title: 'Kontrol Gigi & Berat Badan',
            time: '16:00',
            type: ReminderType.health),
      ],
      photos: [
        const ActivityPhoto(
          id: 'np1',
          title: 'Berjemur di Jendela',
          tag: 'Aktivitas',
          dateLabel: '1 Des',
          bgColor: Color(0xFFFEF08A),
          emoji: '☀️',
        ),
      ],
    ),
  ];

  PetProfile get currentPet => pets[_activeIndex];

  void switchPet() {
    _activeIndex = (_activeIndex + 1) % pets.length;
    notifyListeners();
  }

  void addWeight(double kg) {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des'
    ];
    currentPet.weights.add(WeightRecord(label: months[now.month - 1], kg: kg));
    if (currentPet.weights.length > 7) {
      currentPet.weights.removeAt(0);
    }
    notifyListeners();
  }

  void toggleReminder(String id) {
    final item = currentPet.reminders.firstWhere((r) => r.id == id);
    item.isDone = !item.isDone;
    notifyListeners();
  }

  void addReminder({
    required String title,
    required String detail,
    required String time,
    required ReminderType type,
  }) {
    currentPet.reminders.insert(
      0,
      ReminderItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        detail: detail,
        time: time,
        type: type,
      ),
    );
    notifyListeners();
  }

  void addPhoto({
    required String title,
    required String tag,
    String? localPath,
  }) {
    currentPet.photos.insert(
      0,
      ActivityPhoto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        tag: tag,
        dateLabel: 'Hari ini',
        localPath: localPath,
      ),
    );
    notifyListeners();
  }
}
