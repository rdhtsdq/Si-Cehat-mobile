import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/api/api_client.dart';
import 'package:si_cehat_mobile/core/database/database_helper.dart';
import 'package:si_cehat_mobile/core/services/pending_nutrition_queue.dart';
import 'package:si_cehat_mobile/core/widgets/avatar_image.dart';
import 'package:si_cehat_mobile/data/models/activity_log_model.dart';
import 'package:si_cehat_mobile/data/models/child_model.dart';
import 'package:si_cehat_mobile/data/models/measurement_model.dart';
import 'package:si_cehat_mobile/data/models/mother_model.dart';
import 'package:si_cehat_mobile/data/models/notification_model.dart';
import 'package:si_cehat_mobile/data/models/reminder_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Web localStorage persistence (DatabaseHelper)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      DatabaseHelper.instance.resetFallbackStateForTesting(
        persistInPrefs: true,
      );
    });

    tearDown(() {
      DatabaseHelper.instance.resetFallbackStateForTesting(
        persistInPrefs: false,
      );
    });

    test('persists all tables across simulated browser reload', () async {
      final db = DatabaseHelper.instance;

      await db.updateMotherProfile(
        MotherModel(
          id: 1,
          name: 'Ibu Sari Safari',
          email: 'sari@example.com',
          education: 'S1',
          occupation: 'Guru',
          address: 'Jakarta',
        ),
      );
      final newChildId = await db.insertChild(
        ChildModel(
          id: null,
          name: 'Bima',
          dateOfBirth: '2020-04-10',
          gender: 'Laki-laki',
          healthNotes: 'Alergi kacang',
          isActive: false,
        ),
      );
      await db.setActiveChild(newChildId);
      await db.insertMeasurement(
        MeasurementModel(
          childId: newChildId,
          date: '2026-12-24',
          weight: 16.4,
          height: 104.0,
          source: 'Posyandu',
          notes: 'Sehat',
        ),
      );
      await db.insertReminder(
        ReminderModel(
          title: 'Susu Sore',
          time: '15:30',
          isEnabled: true,
          repeatDays: 'Senin-Jumat',
          category: 'minum',
        ),
      );
      await db.insertNotification(
        NotificationModel(
          id: 'web-notif-1',
          title: 'Halo iOS PWA',
          message: 'Data tersimpan lokal.',
          type: 'SYSTEM',
          isRead: false,
          createdAt: DateTime(2026, 12, 24, 10, 0),
        ),
      );
      await db.insertActivity(
        ActivityLogModel(
          childId: newChildId,
          date: '2026-12-24',
          title: 'Main Bola',
          category: 'Aktivitas Fisik',
          durationMinutes: 25,
          loggedBy: 'child',
        ),
      );
      await db.setWaterGlasses(newChildId, '2026-12-24', 5);
      await db.saveChildEducationProgress(
        newChildId.toString(),
        <String, dynamic>{
          'xp': 140,
          'completed_story_ids': '["s1","s2"]',
          'updated_at': '2026-12-24T10:00:00Z',
        },
      );

      // Simulate full browser refresh: wipe in-memory state while keeping
      // SharedPreferences (localStorage) intact.
      db.resetFallbackStateForTesting(persistInPrefs: true);

      final mother = await db.getMotherProfile();
      expect(mother?.name, 'Ibu Sari Safari');
      expect(mother?.address, 'Jakarta');

      final activeChild = await db.getActiveChild();
      expect(activeChild?.name, 'Bima');
      expect(activeChild?.id, newChildId);

      final measurements = await db.getMeasurements(newChildId);
      expect(measurements, hasLength(1));
      expect(measurements.first.weight, 16.4);

      final reminders = await db.getReminders();
      final customReminder =
          reminders.firstWhere((r) => r.title == 'Susu Sore');
      expect(customReminder.repeatDays, 'Senin-Jumat');

      final notifs = await db.getNotifications();
      expect(notifs.any((n) => n.id == 'web-notif-1'), isTrue);

      final activities = await db.getActivities(newChildId, '2026-12-24');
      expect(activities, hasLength(1));
      expect(activities.first.isFromChild, isTrue);

      expect(await db.getWaterGlasses(newChildId, '2026-12-24'), 5);

      final edu = await db.getChildEducationProgress(newChildId.toString());
      expect(edu?['xp'], 140);
      expect(edu?['completed_story_ids'], '["s1","s2"]');

      // Resetting demo data should also overwrite the persisted snapshot.
      await db.resetDemoData();
      db.resetFallbackStateForTesting(persistInPrefs: true);
      expect((await db.getMotherProfile())?.name, 'Ibu Rina');
      expect(await db.getWaterGlasses(newChildId, '2026-12-24'), 0);
    });
  });

  test('PendingNutritionQueue persists and reads payloads safely', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final queue = PendingNutritionQueue();
    await queue.add(jsonEncode({'childId': '1', 'items': []}));
    expect(await queue.count(), 1);
    await queue.replace(const []);
    expect(await queue.count(), 0);
  });

  test('ApiClient caches guardian data and clears it on clearAuth', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await ApiClient.instance.clearAuth();
    await ApiClient.instance.saveGuardianData({'name': 'Ibu Web'});
    expect((await ApiClient.instance.getSavedGuardianData())?['name'], 'Ibu Web');
    await ApiClient.instance.clearAuth();
    expect(await ApiClient.instance.getSavedGuardianData(), isNull);
  });

  testWidgets('AvatarImage handles base64 data URI without dart:io', (
    tester,
  ) async {
    // 1x1 transparent PNG
    const tinyPngBase64 =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: AvatarImage(avatarUrl: tinyPngBase64, size: 64),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
