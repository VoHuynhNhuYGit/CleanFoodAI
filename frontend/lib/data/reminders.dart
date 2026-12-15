import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';
import '../domain/models.dart';

final reminders = ReminderService();

class ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  final timers = <int, Timer>{};
  Future<void> setup() async {
    if (ready) return;
    if (kIsWeb && !WebFlutterLocalNotificationsPlugin.isSupported) {
      throw const Problem('Trình duyệt chưa hỗ trợ thông báo.');
    }
    if (!kIsWeb) tzdata.initializeTimeZones();
    final ok = await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    if (ok != true) throw const Problem('Thiết bị chưa hỗ trợ nhắc bữa.');
    ready = true;
  }

  Future<bool> permission() async {
    await setup();
    if (kIsWeb) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                WebFlutterLocalNotificationsPlugin
              >()!
              .requestNotificationsPermission() ==
          true;
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return await plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()!
              .requestNotificationsPermission() ??
          false;
    }
    return await plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >()!
            .requestPermissions(alert: true, sound: true) ??
        false;
  }

  Future<void> change(String kind, int? minutes, {bool request = true}) async {
    await setup();
    final id = mealNames.keys.toList().indexOf(kind) + 1;
    if (minutes != null && request && !await permission()) {
      throw const Problem('Chưa được cấp quyền thông báo.');
    }
    timers.remove(id)?.cancel();
    if (!kIsWeb) await plugin.cancel(id: id);
    if (minutes == null) return;
    final hour = minutes ~/ 60, min = minutes % 60;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'meal_daily',
        'Nhắc bữa ăn',
        channelDescription: 'Nhắc ghi nhận bữa ăn đã chọn',
      ),
      iOS: DarwinNotificationDetails(),
    );
    final title = mealNames[kind]!;
    const body = 'Bạn muốn ghi lại bữa ăn hôm nay không?';
    if (kIsWeb) {
      final now = DateTime.now();
      var next = DateTime(now.year, now.month, now.day, hour, min);
      if (!next.isAfter(now)) {
        next = DateTime(now.year, now.month, now.day + 1, hour, min);
      }
      timers[id] = Timer(next.difference(now), () async {
        try {
          await plugin.show(
            id: id,
            title: title,
            body: body,
            notificationDetails: details,
          );
        } finally {
          if (timers.containsKey(id)) {
            await change(kind, minutes, request: false);
          }
        }
      });
    } else {
      final zone = tz.getLocation(
        (await FlutterTimezone.getLocalTimezone()).identifier,
      );
      final now = tz.TZDateTime.now(zone);
      var next = tz.TZDateTime(zone, now.year, now.month, now.day, hour, min);
      if (!next.isAfter(now)) {
        next = tz.TZDateTime(zone, now.year, now.month, now.day + 1, hour, min);
      }
      await plugin.zonedSchedule(
        id: id,
        scheduledDate: next,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: title,
        body: body,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> restore(Map<String, int> schedules) async {
    if (!ready && schedules.isEmpty) return;
    try {
      for (final kind in mealNames.keys) {
        await change(kind, schedules[kind], request: false);
      }
    } catch (_) {
      ready = false;
    }
  }
}
