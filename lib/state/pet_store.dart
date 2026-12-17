import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../models/pet_models.dart';
import '../services/api_service.dart';
import '../services/reminder_notification_service.dart';

class PetStore extends ChangeNotifier {
  PetStore({
    this.parentName = 'Pet Parent',
    this.parentEmail = 'parent@mypetcare.id',
    this.useApi = false,
  })  : pets = useApi ? [] : _seedPets(),
        isLoading = useApi;

  final String parentName;
  final String parentEmail;
  final bool useApi;

  List<PetProfile> pets;
  int _activeIndex = 0;
  bool isLoading;
  String? errorMessage;

  static List<PetProfile> _seedPets() => [
        PetProfile(
          id: 'mochi',
          name: 'Mochi',
          species: 'Anjing',
          breed: 'Golden Retriever',
          icon: Icons.pets_rounded,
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
              icon: Icons.pets_rounded,
            ),
            const ActivityPhoto(
              id: 'p2',
              title: 'Mandi Busa Wangi',
              tag: 'Jadwal Mandi',
              dateLabel: '29 Nov',
              bgColor: Color(0xFFBAE6FD),
              icon: Icons.bathtub_rounded,
            ),
            const ActivityPhoto(
              id: 'p3',
              title: 'Cemilan Sehat',
              tag: 'Kesehatan',
              dateLabel: '27 Nov',
              bgColor: Color(0xFFBBF7D0),
              icon: Icons.cookie_rounded,
            ),
          ],
        ),
        PetProfile(
          id: 'neko',
          name: 'Neko',
          species: 'Kucing',
          breed: 'Scottish Fold',
          icon: Icons.pets_outlined,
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
              icon: Icons.wb_sunny_rounded,
            ),
          ],
        ),
      ];

  int get activeIndex =>
      pets.isEmpty ? 0 : _activeIndex.clamp(0, pets.length - 1);
  PetProfile get currentPet => pets[activeIndex];

  Future<void> loadPetsFromApi() async {
    if (!useApi) return;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      pets = await ApiService.instance.fetchPets();
      _activeIndex = 0;
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectPet(int index) {
    if (index < 0 || index >= pets.length || index == _activeIndex) return;
    _activeIndex = index;
    notifyListeners();
  }

  Future<void> addPet({
    required String name,
    required String species,
    required IconData icon,
    required String breed,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) async {
    final tempId = DateTime.now().millisecondsSinceEpoch.toString();
    pets.add(
      PetProfile(
        id: tempId,
        name: name,
        species: species,
        breed: breed,
        icon: icon,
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

    if (useApi) {
      try {
        final realId = await ApiService.instance.createPet(
          name: name,
          species: species,
          breed: breed,
          icon: icon,
          birthDate: birthDate,
          careDate: careDate,
          isSterilized: isSterilized,
        );
        final idx = pets.indexWhere((p) => p.id == tempId);
        if (idx != -1) {
          pets[idx] = pets[idx].copyWith(id: realId);
          notifyListeners();
        }
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
      }
    }
  }

  Future<void> updatePet(
    int index, {
    required String name,
    required String species,
    required IconData icon,
    required String breed,
    required DateTime birthDate,
    required DateTime careDate,
    required bool isSterilized,
  }) async {
    if (index < 0 || index >= pets.length) return;
    final petId = pets[index].id;
    pets[index] = pets[index].copyWith(
      name: name,
      species: species,
      icon: icon,
      breed: breed,
      birthDate: birthDate,
      careDate: careDate,
      isSterilized: isSterilized,
    );
    notifyListeners();

    if (useApi) {
      try {
        await ApiService.instance.updatePet(
          petId,
          name: name,
          species: species,
          breed: breed,
          icon: icon,
          birthDate: birthDate,
          careDate: careDate,
          isSterilized: isSterilized,
        );
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
      }
    }
  }

  void switchPet() {
    if (pets.isEmpty) return;
    _activeIndex = (_activeIndex + 1) % pets.length;
    notifyListeners();
  }

  Future<void> addWeight(double kg) async {
    if (pets.isEmpty) return;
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
    final pet = currentPet;
    pet.weights.add(WeightRecord(label: months[now.month - 1], kg: kg));
    if (pet.weights.length > 7) {
      pet.weights.removeAt(0);
    }
    notifyListeners();

    if (useApi) {
      try {
        await ApiService.instance.addWeight(pet.id, kg);
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
      }
    }
  }

  Future<void> toggleReminder(String id) async {
    if (pets.isEmpty) return;
    final item = currentPet.reminders.firstWhere((r) => r.id == id);
    item.isDone = !item.isDone;
    notifyListeners();

    final notifId = item.id.hashCode & 0x7FFFFFFF;
    if (item.isDone) {
      ReminderNotificationService.instance.cancelNotification(notifId);
    } else {
      ReminderNotificationService.instance.scheduleDailyReminder(
        id: notifId,
        title: 'Pengingat ${currentPet.name}: ${item.title}',
        body: item.detail,
        timeHHmm: item.time,
      );
    }

    if (useApi) {
      try {
        await ApiService.instance.toggleReminder(id);
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
      }
    }
  }

  Future<void> addReminder({
    required String title,
    required String detail,
    required String time,
    required ReminderType type,
    bool syncToCalendar = true,
  }) async {
    if (pets.isEmpty) return;
    final pet = currentPet;
    late String id;
    if (useApi) {
      try {
        final created = await ApiService.instance.addReminder(
          pet.id,
          title: title,
          detail: detail,
          time: time,
          type: type,
          syncToCalendar: syncToCalendar,
        );
        id = created.id;
        pet.reminders.insert(0, created);
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
        rethrow;
      }
    } else {
      id = DateTime.now().millisecondsSinceEpoch.toString();
      pet.reminders.insert(
        0,
        ReminderItem(
          id: id,
          title: title,
          detail: detail,
          time: time,
          type: type,
        ),
      );
    }
    notifyListeners();

    final notifId = id.hashCode & 0x7FFFFFFF;
    await ReminderNotificationService.instance.scheduleDailyReminder(
      id: notifId,
      title: 'Pengingat ${pet.name}: $title',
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
        title: '${pet.name}: $title',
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
    if (pets.isEmpty) return;
    final pet = currentPet;

    if (useApi) {
      try {
        await ApiService.instance.addCalendarEvent(
          pet.id,
          day: day,
          title: title,
          time: time,
          type: type,
          syncToCalendar: syncToCalendar,
        );
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
        rethrow;
      }
    }

    pet.events.add(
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

    await ReminderNotificationService.instance
        .scheduleCalendarEventNotification(
      id: ('${pet.id}_${day}_$title').hashCode & 0x7FFFFFFF,
      title: 'Jadwal ${pet.name}: $title',
      body: 'Pukul $time WIB',
      dateTime: scheduled,
    );

    if (syncToCalendar) {
      await ReminderNotificationService.instance.addEventToPhoneCalendar(
        title: '${pet.name}: $title',
        description: 'Jadwal perawatan dari MyPetCare',
        start: scheduled,
      );
    }
  }

  Future<void> addPhoto({
    required String title,
    required String tag,
    required DateTime capturedAt,
    String? localPath,
    Uint8List? imageBytes,
  }) async {
    if (pets.isEmpty) return;
    final pet = currentPet;

    if (useApi) {
      try {
        final uploaded = await ApiService.instance.uploadPhoto(
          pet.id,
          title: title,
          tag: tag,
          capturedAt: capturedAt,
          filePath: localPath,
          imageBytes: imageBytes,
        );
        pet.photos.insert(0, uploaded);
        notifyListeners();
        return;
      } catch (e) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        notifyListeners();
        rethrow;
      }
    }

    pet.photos.insert(
      0,
      ActivityPhoto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        tag: tag,
        dateLabel: _photoDateLabel(capturedAt),
        capturedAt: capturedAt,
        localPath: localPath,
      ),
    );
    notifyListeners();
  }

  Future<void> updatePhoto({
    required String id,
    required String title,
    required String tag,
    required DateTime capturedAt,
  }) async {
    if (pets.isEmpty) return;
    final pet = currentPet;
    final index = pet.photos.indexWhere((photo) => photo.id == id);
    if (index == -1) return;

    try {
      final updated = useApi
          ? await ApiService.instance.updatePhoto(
              id,
              title: title,
              tag: tag,
              capturedAt: capturedAt,
            )
          : pet.photos[index].copyWith(
              title: title,
              tag: tag,
              dateLabel: _photoDateLabel(capturedAt),
              capturedAt: capturedAt,
            );
      pet.photos[index] = updated;
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deletePhoto(String id) async {
    if (pets.isEmpty) return;
    final pet = currentPet;
    try {
      if (useApi) await ApiService.instance.deletePhoto(id);
      pet.photos.removeWhere((photo) => photo.id == id);
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  String _photoDateLabel(DateTime date) {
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
      'Des',
    ];
    final now = DateTime.now();
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return 'Hari ini';
    }
    return '${date.day} ${months[date.month - 1]}';
  }
}
