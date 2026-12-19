import 'package:class_track/core/remote/network/firebas_manager.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:geolocator/geolocator.dart';

/// Firebase-backed implementation of [AttendanceRepository].
class FirebaseAttendanceRepository implements AttendanceRepository {
  @override
  Stream<List<AttendanceRecordModel>> attendanceRecordsStream({
    required String sessionId,
    required String teacherId,
  }) {
    return FirebaseManager.attendanceRecordsStream(
      sessionId: sessionId,
      teacherId: teacherId,
    );
  }

  @override
  Future<List<AttendanceRecordModel>> getSessionRecords({
    required String sessionId,
    required String teacherId,
  }) {
    return FirebaseManager.getSessionRecords(
      sessionId: sessionId,
      teacherId: teacherId,
    );
  }

  @override
  Future<List<AttendanceRecordModel>> getClassRecords(String classId) {
    return FirebaseManager.getClassRecords(classId);
  }

  @override
  Future<void> savePunchIn({
    required SessionStatusModel session,
    required Position position,
    required double distanceMeters,
    required bool accepted,
    required bool mockLocation,
    Map<String, int>? answers,
  }) {
    return FirebaseManager.savePunchIn(
      session: session,
      position: position,
      distanceMeters: distanceMeters,
      accepted: accepted,
      mockLocation: mockLocation,
      answers: answers,
    );
  }

  @override
  Future<AttendanceRecordModel?> getMyRecord(String sessionId) {
    return FirebaseManager.getMyRecord(sessionId);
  }

  @override
  Future<List<AttendanceRecordModel>> getMyRecords() {
    return FirebaseManager.getMyRecords();
  }

  @override
  String messageFor(Object error) {
    return FirebaseManager.messageFor(error);
  }
}
