import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_plan.dart';
import 'reminder_service.dart';

ReminderService? createReminderService() =>
    defaultTargetPlatform == TargetPlatform.android
    ? AndroidReminderService()
    : null;

const _icon = 'ic_notifikasi';
const _color = Color(0xFF5497C4);

/// Pengingat memakai notifikasi terjadwal Android. Tidak ada yang boleh sampai
/// membuat aplikasinya berhenti: pengingat yang gagal cukup dicatat.
class AndroidReminderService implements ReminderService {
  final _plugin = FlutterLocalNotificationsPlugin();
  var _zonesLoaded = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<void> init(void Function(String payload) onTap) => _safely(
    () => _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
      onDidReceiveNotificationResponse: (response) {
        if (response.payload case final payload?) onTap(payload);
      },
    ),
  );

  @override
  Future<String?> launchPayload() => _safely(() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return (details?.didNotificationLaunchApp ?? false)
        ? details?.notificationResponse?.payload
        : null;
  });

  @override
  Future<bool> allowed() async =>
      await _safely(() async => _android?.areNotificationsEnabled()) ?? false;

  @override
  Future<bool> requestPermission() async {
    await _safely(() async => _android?.requestNotificationsPermission());
    return allowed();
  }

  @override
  Future<void> openSettings() =>
      _safely(() async => _android?.openAppNotificationSettings());

  @override
  Future<String> timeZone() async =>
      await _safely(
        () async => (await FlutterTimezone.getLocalTimezone()).identifier,
      ) ??
      'UTC';

  @override
  Future<void> replaceAll(
    ReminderPlan plan,
    Map<ReminderKind, String> channels,
  ) async {
    if (!_zonesLoaded) {
      tzdata.initializeTimeZones();
      _zonesLoaded = true;
    }
    tz.Location zone;
    try {
      zone = tz.getLocation(await timeZone());
    } on Object {
      zone = tz.UTC; // Waktunya tetap saat yang sama.
    }
    await _safely(() async {
      final wanted = {
        for (final reminder in plan.upcoming) reminder.id,
        ...plan.keep,
      };
      for (final pending in await _plugin.pendingNotificationRequests()) {
        if (!wanted.contains(pending.id)) await _plugin.cancel(id: pending.id);
      }
    });
    final exact =
        await _safely(() async => _android?.canScheduleExactNotifications()) ??
        false;
    // Menjadwalkan dengan ID yang sama menimpa jadwal lamanya.
    for (final reminder in plan.upcoming) {
      Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
        id: reminder.id,
        title: reminder.title,
        body: reminder.body,
        payload: reminder.payload,
        scheduledDate: tz.TZDateTime.from(reminder.when, zone),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'pengingat_${reminder.kind.name}',
            channels[reminder.kind]!,
            icon: _icon,
            color: _color,
            importance: Importance.high,
            priority: Priority.high,
            styleInformation: BigTextStyleInformation(reminder.body),
          ),
        ),
        androidScheduleMode: mode,
      );
      try {
        await schedule(
          exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      } on Object catch (error) {
        debugPrint('Pengingat: $error');
        // Izin tepat waktunya bisa saja baru dicabut.
        await _safely(
          () => schedule(AndroidScheduleMode.inexactAllowWhileIdle),
        );
      }
    }
  }

  @override
  Future<void> cancelAll() => _safely(_plugin.cancelAll);

  Future<T?> _safely<T>(Future<T?> Function() action) async {
    try {
      return await action();
    } on Object catch (error) {
      debugPrint('Pengingat: $error');
      return null;
    }
  }
}
