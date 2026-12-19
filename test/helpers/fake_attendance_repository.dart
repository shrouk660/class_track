import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:geolocator/geolocator.dart';

/// Test double: controls getMyRecord and records every savePunchIn call.
class FakeAttendanceRepository implements AttendanceRepository {
  FakeAttendanceRepository({this.myRecord});

  /// When set, getMyRecord returns it (the already-recorded case).
  AttendanceRecordModel? myRecord;

  int savePunchInCalls = 0;
  bool? lastAccepted;
  bool? lastMockLocation;
  double? lastDistanceMeters;
  Map<String, int>? lastAnswers;

  @override
  Future<AttendanceRecordModel?> getMyRecord(String sessionId) async => myRecord;

  @override
  Future<void> savePunchIn({
    required SessionStatusModel session,
    required Position position,
    required double distanceMeters,
    required bool accepted,
    required bool mockLocation,
    Map<String, int>? answers,
  }) async {
    savePunchInCalls++;
    lastAccepted = accepted;
    lastMockLocation = mockLocation;
    lastDistanceMeters = distanceMeters;
    lastAnswers = answers;
  }

  @override
  Stream<List<AttendanceRecordModel>> attendanceRecordsStream({
    required String sessionId,
    required String teacherId,
  }) =>
      const Stream.empty();

  @override
  Future<List<AttendanceRecordModel>> getSessionRecords({
    required String sessionId,
    required String teacherId,
  }) async =>
      const [];

  @override
  Future<List<AttendanceRecordModel>> getClassRecords(String classId) async =>
      const [];

  @override
  Future<List<AttendanceRecordModel>> getMyRecords() async => const [];

  @override
  String messageFor(Object error) => 'error';
}

/// An open session centred on 30.0444 / 31.2357, 25 m radius by default.
SessionStatusModel fakeSession({
  String sessionId = 'session-1',
  int radiusMeters = 25,
  bool detectMock = true,
}) {
  final started = DateTime.now().subtract(const Duration(seconds: 10));
  return SessionStatusModel(
    sessionId: sessionId,
    classId: 'class-1',
    className: 'Mobile Programming II',
    sessionNumber: 'ATT-2026-1218-001',
    mode: 'punchIn',
    status: 'active',
    teacherId: 'teacher-1',
    teacherName: 'Dr. Sara',
    latitude: 30.0444,
    longitude: 31.2357,
    radiusMeters: radiusMeters,
    detectMock: detectMock,
    startedAt: started,
    expiresAt: started.add(const Duration(seconds: 120)),
  );
}

Position fakePosition({
  double latitude = 30.0444,
  double longitude = 31.2357,
  double accuracy = 5,
  bool isMocked = false,
}) {
  return Position(
    latitude: latitude,
    longitude: longitude,
    timestamp: DateTime(2026, 12, 18),
    accuracy: accuracy,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speed: 0,
    speedAccuracy: 0,
    isMocked: isMocked,
  );
}

AttendanceRecordModel fakeRecord({String sessionId = 'session-1'}) {
  return AttendanceRecordModel(
    id: sessionId + '_student-1',
    sessionId: sessionId,
    classId: 'class-1',
    teacherId: 'teacher-1',
    studentUid: 'student-1',
    studentName: 'Student',
    studentId: '20231488',
    status: 'rejected',
    distanceMeters: 40,
    checkedInAt: DateTime.now(),
  );
}
