import 'package:class_track/model/session_status_model.dart';
import 'package:class_track/ui/punch_in_screen/widget/punch_in_content.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

void main() {
  setUpAll(() async {
    await initTestLocalization();
  });

  testWidgets(
    'PunchInContent calls onPunchIn on tap and disables button with spinner while isLocating is true',
    (tester) async {
      tester.view.physicalSize = const Size(390, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final now = DateTime.now();
      final session = SessionStatusModel(
        sessionId: 'session-1',
        classId: 'class-1',
        className: 'Algorithms',
        sessionNumber: 'ATT-2026-0510-001',
        mode: 'punchIn',
        status: 'active',
        teacherId: 'teacher-1',
        teacherName: 'Dr. Sara',
        latitude: 30.0,
        longitude: 31.0,
        radiusMeters: 50,
        detectMock: true,
        startedAt: now.subtract(const Duration(seconds: 20)),
        expiresAt: now.add(const Duration(seconds: 100)),
      );

      var punchInCount = 0;

      await pumpApp(
        tester,
        PunchInContent(
          session: session,
          isLocating: false,
          onPunchIn: () => punchInCount++,
        ),
      );

      final buttonFinder = find.byType(FilledButton);
      expect(tester.widget<FilledButton>(buttonFinder).onPressed, isNotNull);
      await tester.tap(buttonFinder);
      await tester.pump();
      expect(punchInCount, 1);

      await pumpApp(
        tester,
        PunchInContent(
          session: session,
          isLocating: true,
          onPunchIn: () => punchInCount++,
        ),
      );

      final disabledButton = tester.widget<FilledButton>(buttonFinder);
      expect(disabledButton.onPressed, isNull);
      expect(
        find.descendant(
          of: buttonFinder,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );

      await tester.tap(buttonFinder);
      await tester.pump();
      expect(punchInCount, 1);
    },
  );
}
