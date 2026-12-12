import 'package:flutter/material.dart';
import '../models/pet_models.dart';
import '../services/reminder_notification_service.dart';

class PetStore extends ChangeNotifier {
  PetStore({
    this.parentName = 'Pet Parent',
    this.parentEmail = 'parent@mypetcare.id',
  });

  final String parentName;
  final String parentEmail;
  int _activeIndex = 0;

  final List<PetProfile> pets = [
    PetProfile(
      id: 'mochi',
      name: 'Mochi',
      species: 'Anjing',
      breed: 'Golden Retriever',
      emoji: '🐶',
      birthDate: DateTime(2024, 5, 12),
      careDate: DateTime(2024, 7, 20),
      isSterilized: true,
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
      events: [
        const CalendarEvent(
            day: 1,
            title: 'Vitamin & Mandi Rutin',
            time: '08:00',
            type: ReminderType.medicine),
        const CalendarEvent(
            day: 5,
            title: 'Cek Berat Badan Mingguan',
            time: '09:00',
            type: ReminderType.health),
        const CalendarEvent(
            day: 12,
            title: 'Vaksin Booster Tahunan',
            time: '14:00',
            type: ReminderType.health),
        const CalendarEvent(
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
      species: 'Kucing',
      breed: 'Scottish Fold',
      emoji: '🐱',
      birthDate: DateTime(2025, 1, 8),
      careDate: DateTime(2025, 3, 15),
      isSterilized: false,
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
      events: [
        const CalendarEvent(
            day: 2,
            title: 'Grooming & Sisir Bulu',
            time: '11:00',
            type: ReminderType.bath),
        const CalendarEvent(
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

  int get activeIndex => _activeIndex;
  PetProfile get currentPet => pets[_activeIndex];

  void selectPet(int index) {
    if (index < 0 || index >= pets.length || index == _activeIndex) return;
    _activeIndex = index;
    notifyListeners();
  }

  void addPet({
    required String name,
    required String species,
    required String emoji,
    required String breed,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) {
    pets.add(
      PetProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        species: species,
        breed: breed,
        emoji: emoji,
        birthDate: birthDate,
        careDate: careDate,
        isSterilized: isSterilized,
        targetWeight: '-',
        weights: [],
        reminders: [],
        events: [],
        photos: [],
      ),
    );
    _activeIndex = pets.length - 1;
    notifyListeners();
  }

  void updatePet(
    int index, {
    required String name,
    required String species,
    required String emoji,
    required String breed,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) {
    if (index < 0 || index >= pets.length) return;
    pets[index] = pets[index].copyWith(
      name: name,
      species: species,
      emoji: emoji,
      breed: breed,
      birthDate: birthDate,
      careDate: careDate,
      isSterilized: isSterilized,
    );
    notifyListeners();
  }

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

    final notifId = item.id.hashCode & 0x7FFFFFFF;
    if (item.isDone) {
      ReminderNotificationService.instance.cancelNotification(notifId);
    } else {
      ReminderNotificationService.instance.scheduleDailyReminder(
        id: notifId,
        title: '${currentPet.emoji} Pengingat ${currentPet.name}: ${item.title}',
        body: item.detail,
        timeHHmm: item.time,
      );
    }
  }

  Future<void> addReminder({
    required String title,
    required String detail,
    required String time,
    required ReminderType type,
    bool syncToCalendar = true,
  }) async {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    currentPet.reminders.insert(
      0,
      ReminderItem(
        id: id,
        title: title,
        detail: detail,
        time: time,
        type: type,
      ),
    );
    notifyListeners();

    final notifId = id.hashCode & 0x7FFFFFFF;
    await ReminderNotificationService.instance.scheduleDailyReminder(
      id: notifId,
      title: '${currentPet.emoji} Pengingat ${currentPet.name}: $title',
      body: detail,
      timeHHmm: time,
    );

    if (syncToCalendar) {
      final parts = time.split(':');
      final now = DateTime.now();
      final start = DateTime(
        now.year,
        now.month,
        now.day,
        int.tryParse(parts[0]) ?? 9,
        parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
      );
      await ReminderNotificationService.instance.addEventToPhoneCalendar(
        title: '${currentPet.name}: $title',
        description: detail,
        start: start,
      );
    }
  }

  Future<void> addCalendarEvent({
    required int day,
    required String title,
    required String time,
    required ReminderType type,
    bool syncToCalendar = true,
  }) async {
    currentPet.events.add(
      CalendarEvent(day: day, title: title, time: time, type: type),
    );
    notifyListeners();

    final now = DateTime.now();
    final parts = time.split(':');
    final scheduled = DateTime(
      now.year,
      now.month,
      day,
      int.tryParse(parts[0]) ?? 9,
      parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0,
    );

    await ReminderNotificationService.instance.scheduleCalendarEventNotification(
      id: ('${currentPet.id}_${day}_$title').hashCode & 0x7FFFFFFF,
      title: '${currentPet.emoji} Jadwal ${currentPet.name}: $title',
      body: 'Pukul $time WIB',
      dateTime: scheduled,
    );

    if (syncToCalendar) {
      await ReminderNotificationService.instance.addEventToPhoneCalendar(
        title: '${currentPet.name}: $title',
        description: 'Jadwal perawatan dari MyPetCare',
        start: scheduled,
      );
    }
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
