import 'package:class_track/model/session_status_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'SessionStatusModel.isOpenAt checks active status and future non-null expiresAt',
    () {
      final now = DateTime(2026, 5, 10, 10, 0, 0);

      SessionStatusModel build({
        String status = 'active',
        DateTime? expiresAt,
      }) {
        return SessionStatusModel(
          sessionId: 'session-1',
          classId: 'class-1',
          className: 'Algorithms',
          sessionNumber: 'ATT-2026-0510-001',
          mode: 'punchIn',
          status: status,
          teacherId: 'teacher-1',
          teacherName: 'Dr. Sara',
          latitude: 30.0,
          longitude: 31.0,
          radiusMeters: 50,
          detectMock: true,
          startedAt: now.subtract(const Duration(minutes: 1)),
          expiresAt: expiresAt,
        );
      }

      expect(
        build(expiresAt: now.add(const Duration(seconds: 30))).isOpenAt(now),
        isTrue,
      );
      expect(build(expiresAt: now).isOpenAt(now), isFalse);
      expect(
        build(expiresAt: now.subtract(const Duration(seconds: 1))).isOpenAt(now),
        isFalse,
      );
      expect(
        build(
          status: 'closed',
          expiresAt: now.add(const Duration(minutes: 1)),
        ).isOpenAt(now),
        isFalse,
      );
      expect(build(expiresAt: null).isOpenAt(now), isFalse);
    },
  );
}
