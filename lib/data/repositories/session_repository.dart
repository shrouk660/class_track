import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/session_status_model.dart';

/// Contract for attendance session operations.
abstract interface class SessionRepository {
  Future<int> getClassSessionsCount(String classId);

  Future<AttendanceSessionModel> createAttendanceSession({
    required String classId,
    required String className,
    required String mode,
    required int radiusMeters,
    required double latitude,
    required double longitude,
    required double accuracy,
    required bool detectMock,
  });

  Future<List<AttendanceSessionModel>> getClassSessions(String classId);

  Future<SessionStatusModel?> getOpenSessionStatus(String classId);
}
