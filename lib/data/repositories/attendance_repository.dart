import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:geolocator/geolocator.dart';

/// Contract for attendance record and punch-in operations.
abstract interface class AttendanceRepository {
  Stream<List<AttendanceRecordModel>> attendanceRecordsStream({
    required String sessionId,
    required String teacherId,
  });

  Future<List<AttendanceRecordModel>> getSessionRecords({
    required String sessionId,
    required String teacherId,
  });

  Future<List<AttendanceRecordModel>> getClassRecords(String classId);

  Future<void> savePunchIn({
    required SessionStatusModel session,
    required Position position,
    required double distanceMeters,
    required bool accepted,
    required bool mockLocation,
    Map<String, int>? answers,
  });

  Future<AttendanceRecordModel?> getMyRecord(String sessionId);

  Future<List<AttendanceRecordModel>> getMyRecords();

  String messageFor(Object error);
}
