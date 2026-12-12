import 'dart:io';

import 'package:device_calendar/device_calendar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Mengelola izin runtime, notifikasi/alarm terjadwal, dan sinkronisasi kalender ponsel.
class ReminderNotificationService {
  ReminderNotificationService._();
  static final ReminderNotificationService instance =
      ReminderNotificationService._();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  final DeviceCalendarPlugin _calendarPlugin = DeviceCalendarPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _notifications.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );
    _initialized = true;
  }

  /// Meminta izin Notifikasi, Exact Alarm (Android), Kalender, dan Reminders (iOS).
  Future<bool> requestAllPermissions() async {
    await init();

    final notifStatus = await Permission.notification.request();

    if (Platform.isAndroid) {
      final alarmStatus = await Permission.scheduleExactAlarm.status;
      if (!alarmStatus.isGranted) {
        await Permission.scheduleExactAlarm.request();
      }
    }

    final calendarStatus = await Permission.calendarFullAccess.request();

    if (Platform.isIOS) {
      await Permission.reminders.request();
    }

    return notifStatus.isGranted && calendarStatus.isGranted;
  }

  /// Menjadwalkan notifikasi harian pada jam tertentu (format `HH:mm`).
  Future<void> scheduleDailyReminder({
    required int id,
    required String title,
    required String body,
    required String timeHHmm,
  }) async {
    await init();
    final parts = timeHHmm.split(':');
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts.length > 1 ? (int.tryParse(parts[1]) ?? 0) : 0;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'mypetcare_reminders',
        'Pengingat Perawatan Hewan',
        channelDescription: 'Notifikasi & alarm jadwal perawatan hewan',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Menjadwalkan notifikasi satu kali untuk tanggal & jam tertentu di Kalender.
  Future<void> scheduleCalendarEventNotification({
    required int id,
    required String title,
    required String body,
    required DateTime dateTime,
  }) async {
    await init();
    final scheduled = tz.TZDateTime.from(dateTime, tz.local);
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'mypetcare_calendar',
        'Kalender Perawatan Hewan',
        channelDescription: 'Notifikasi agenda kalender perawatan hewan',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelNotification(int id) async {
    await init();
    await _notifications.cancel(id);
  }

  /// Menyimpan jadwal ke aplikasi Kalender bawaan ponsel dengan pengingat tepat waktu.
  Future<bool> addEventToPhoneCalendar({
    required String title,
    required String description,
    required DateTime start,
    Duration duration = const Duration(minutes: 30),
  }) async {
    final perm = await _calendarPlugin.hasPermissions();
    if (!(perm.data ?? false)) {
      final req = await _calendarPlugin.requestPermissions();
      if (!(req.data ?? false)) return false;
    }

    final calendarsResult = await _calendarPlugin.retrieveCalendars();
    final calendars = calendarsResult.data;
    if (calendars == null || calendars.isEmpty) return false;

    final targetCalendar = calendars.firstWhere(
      (c) => !(c.isReadOnly ?? true),
      orElse: () => calendars.first,
    );

    final event = Event(
      targetCalendar.id,
      title: title,
      description: description,
      start: tz.TZDateTime.from(start, tz.local),
      end: tz.TZDateTime.from(start.add(duration), tz.local),
      reminders: [Reminder(minutes: 0)],
    );

    final result = await _calendarPlugin.createOrUpdateEvent(event);
    return result?.isSuccess ?? false;
  }
}
