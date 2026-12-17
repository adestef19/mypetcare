import 'package:flutter/material.dart';

enum ReminderType { medicine, bath, health }

/// Memetakan kunci ikon standar dari SQL (`icon_key`) ke [IconData] Flutter
/// agar tree-shaking ikon tetap aman dan database bebas emoji.
class AppIconMapper {
  static const Map<String, IconData> _byKey = {
    'pets': Icons.pets_rounded,
    'pets_outlined': Icons.pets_outlined,
    'cruelty_free': Icons.cruelty_free_rounded,
    'flutter_dash': Icons.flutter_dash_rounded,
    'pest_control_rodent': Icons.pest_control_rodent_rounded,
    'category': Icons.category_rounded,
    'photo_camera': Icons.photo_camera_rounded,
    'bathtub': Icons.bathtub_rounded,
    'cookie': Icons.cookie_rounded,
    'wb_sunny': Icons.wb_sunny_rounded,
  };

  static IconData fromKey(
    String? key, {
    IconData fallback = Icons.pets_rounded,
  }) {
    return _byKey[key] ?? fallback;
  }

  static String toKey(IconData icon) {
    for (final entry in _byKey.entries) {
      if (entry.value == icon) return entry.key;
    }
    return 'pets';
  }
}

class WeightRecord {
  final String label;
  final double kg;

  const WeightRecord({required this.label, required this.kg});

  factory WeightRecord.fromJson(Map<String, dynamic> json) => WeightRecord(
        label: (json['label'] ?? '').toString(),
        kg: (json['kg'] as num).toDouble(),
      );
}

class ReminderItem {
  final String id;
  final String title;
  final String detail;
  final String time;
  final ReminderType type;
  bool isDone;

  ReminderItem({
    required this.id,
    required this.title,
    required this.detail,
    required this.time,
    required this.type,
    this.isDone = false,
  });

  factory ReminderItem.fromJson(Map<String, dynamic> json) => ReminderItem(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        detail: (json['detail'] ?? '').toString(),
        time: (json['time'] ?? '08:00').toString(),
        type: ReminderType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => ReminderType.medicine,
        ),
        isDone: json['isDone'] == true || json['isDone'] == 1,
      );
}

class CalendarEvent {
  final int day;
  final String title;
  final String time;
  final ReminderType type;

  const CalendarEvent({
    required this.day,
    required this.title,
    required this.time,
    required this.type,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) => CalendarEvent(
        day: (json['day'] as num).toInt(),
        title: (json['title'] ?? '').toString(),
        time: (json['time'] ?? '09:00').toString(),
        type: ReminderType.values.firstWhere(
          (t) => t.name == json['type'],
          orElse: () => ReminderType.health,
        ),
      );
}

class ActivityPhoto {
  final String id;
  final String title;
  final String tag;
  final String dateLabel;
  final DateTime? capturedAt;
  final String? localPath;
  final Color bgColor;
  final IconData icon;

  const ActivityPhoto({
    required this.id,
    required this.title,
    required this.tag,
    required this.dateLabel,
    this.capturedAt,
    this.localPath,
    this.bgColor = const Color(0xFFFEF08A),
    this.icon = Icons.photo_camera_rounded,
  });

  factory ActivityPhoto.fromJson(Map<String, dynamic> json) => ActivityPhoto(
        id: json['id'].toString(),
        title: (json['title'] ?? '').toString(),
        tag: (json['tag'] ?? 'Aktivitas').toString(),
        dateLabel: (json['dateLabel'] ?? 'Hari ini').toString(),
        capturedAt: DateTime.tryParse(
              (json['capturedAt'] ?? json['captured_at'] ?? '').toString(),
            ) ??
            DateTime.now(),
        localPath: json['imageUrl']?.toString(),
        bgColor: Color(
          int.tryParse(json['bgColor']?.toString() ?? '0xFFFEF08A') ??
              0xFFFEF08A,
        ),
        icon: AppIconMapper.fromKey(
          json['iconKey']?.toString(),
          fallback: Icons.photo_camera_rounded,
        ),
      );

  ActivityPhoto copyWith({
    String? title,
    String? tag,
    String? dateLabel,
    DateTime? capturedAt,
    String? localPath,
  }) {
    return ActivityPhoto(
      id: id,
      title: title ?? this.title,
      tag: tag ?? this.tag,
      dateLabel: dateLabel ?? this.dateLabel,
      capturedAt: capturedAt ?? this.capturedAt,
      localPath: localPath ?? this.localPath,
      bgColor: bgColor,
      icon: icon,
    );
  }
}

class VetClinic {
  final String id;
  final String name;
  final String address;
  final String openStatus;
  final double rating;
  final double latOffset;
  final double lngOffset;

  const VetClinic({
    required this.id,
    required this.name,
    required this.address,
    required this.openStatus,
    required this.rating,
    required this.latOffset,
    required this.lngOffset,
  });

  factory VetClinic.fromJson(Map<String, dynamic> json) => VetClinic(
        id: json['id'].toString(),
        name: (json['name'] ?? '').toString(),
        address: (json['address'] ?? '').toString(),
        openStatus: (json['openStatus'] ?? '').toString(),
        rating: (json['rating'] as num).toDouble(),
        latOffset: (json['latOffset'] as num).toDouble(),
        lngOffset: (json['lngOffset'] as num).toDouble(),
      );
}

class PetProfile {
  final String id;
  final String name;
  final String species;
  final String breed;
  final IconData icon;
  final DateTime birthDate;
  final DateTime careDate;
  final bool isSterilized;
  final String targetWeight;
  final List<WeightRecord> weights;
  final List<ReminderItem> reminders;
  final List<CalendarEvent> events;
  final List<ActivityPhoto> photos;

  PetProfile({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.icon,
    required this.birthDate,
    required this.careDate,
    required this.isSterilized,
    required this.targetWeight,
    required this.weights,
    required this.reminders,
    required this.events,
    required this.photos,
  });

  factory PetProfile.fromJson(Map<String, dynamic> json) => PetProfile(
        id: json['id'].toString(),
        name: (json['name'] ?? '').toString(),
        species: (json['species'] ?? 'Lainnya').toString(),
        breed: (json['breed'] ?? '').toString(),
        icon: AppIconMapper.fromKey(
          json['iconKey']?.toString(),
          fallback: Icons.pets_rounded,
        ),
        birthDate: DateTime.parse(json['birthDate'].toString()),
        careDate: DateTime.parse(json['careDate'].toString()),
        isSterilized: json['isSterilized'] == true || json['isSterilized'] == 1,
        targetWeight: (json['targetWeight'] ?? '-').toString(),
        weights: ((json['weights'] as List?) ?? const [])
            .map((w) => WeightRecord.fromJson(w as Map<String, dynamic>))
            .toList(),
        reminders: ((json['reminders'] as List?) ?? const [])
            .map((r) => ReminderItem.fromJson(r as Map<String, dynamic>))
            .toList(),
        events: ((json['events'] as List?) ?? const [])
            .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
        photos: ((json['photos'] as List?) ?? const [])
            .map((p) => ActivityPhoto.fromJson(p as Map<String, dynamic>))
            .toList(),
      );

  PetProfile copyWith({
    String? id,
    String? name,
    String? species,
    String? breed,
    IconData? icon,
    DateTime? birthDate,
    DateTime? careDate,
    bool? isSterilized,
    String? targetWeight,
  }) {
    return PetProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      icon: icon ?? this.icon,
      birthDate: birthDate ?? this.birthDate,
      careDate: careDate ?? this.careDate,
      isSterilized: isSterilized ?? this.isSterilized,
      targetWeight: targetWeight ?? this.targetWeight,
      weights: weights,
      reminders: reminders,
      events: events,
      photos: photos,
    );
  }

  double get latestWeight => weights.isNotEmpty ? weights.last.kg : 0.0;
}
