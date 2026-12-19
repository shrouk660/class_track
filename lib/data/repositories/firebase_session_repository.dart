import 'package:class_track/core/remote/network/firebas_manager.dart';
import 'package:class_track/data/repositories/session_repository.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/session_status_model.dart';

/// Firebase-backed implementation of [SessionRepository].
class FirebaseSessionRepository implements SessionRepository {
  @override
  Future<int> getClassSessionsCount(String classId) {
    return FirebaseManager.getClassSessionsCount(classId);
  }

  @override
  Future<AttendanceSessionModel> createAttendanceSession({
    required String classId,
    required String className,
    required String mode,
    required int radiusMeters,
    required double latitude,
    required double longitude,
    required double accuracy,
    required bool detectMock,
  }) {
    return FirebaseManager.createAttendanceSession(
      classId: classId,
      className: className,
      mode: mode,
      radiusMeters: radiusMeters,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
      detectMock: detectMock,
    );
  }

  @override
  Future<List<AttendanceSessionModel>> getClassSessions(String classId) {
    return FirebaseManager.getClassSessions(classId);
  }

  @override
  Future<SessionStatusModel?> getOpenSessionStatus(String classId) {
    return FirebaseManager.getOpenSessionStatus(classId);
  }
}
