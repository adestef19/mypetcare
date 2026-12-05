import 'package:flutter/material.dart';

enum ReminderType { medicine, bath, health }

class WeightRecord {
  final String label;
  final double kg;

  const WeightRecord({required this.label, required this.kg});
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
}

class ActivityPhoto {
  final String id;
  final String title;
  final String tag;
  final String dateLabel;
  final String? localPath;
  final Color bgColor;
  final String emoji;

  const ActivityPhoto({
    required this.id,
    required this.title,
    required this.tag,
    required this.dateLabel,
    this.localPath,
    this.bgColor = const Color(0xFFFEF08A),
    this.emoji = '📸',
  });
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
}

class PetProfile {
  final String id;
  final String name;
  final String species;
  final String breed;
  final String emoji;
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
    required this.emoji,
    required this.birthDate,
    required this.careDate,
    required this.isSterilized,
    required this.targetWeight,
    required this.weights,
    required this.reminders,
    required this.events,
    required this.photos,
  });

  PetProfile copyWith({
    String? name,
    String? species,
    String? breed,
    String? emoji,
    DateTime? birthDate,
    DateTime? careDate,
    bool? isSterilized,
    String? targetWeight,
  }) {
    return PetProfile(
      id: id,
      name: name ?? this.name,
      species: species ?? this.species,
      breed: breed ?? this.breed,
      emoji: emoji ?? this.emoji,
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
