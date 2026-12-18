import 'package:cloud_firestore/cloud_firestore.dart';

enum AttendanceMode {
  punchIn('punchIn'),
  quiz('quiz');

  const AttendanceMode(this.value);

  final String value;
}

class AttendanceSessionModel {
  final String id;
  final String classId;
  final String className;
  final String teacherId;
  final String sessionNumber;
  final String mode;
  final int radiusMeters;
  final int durationSeconds;
  final double latitude;
  final double longitude;
  final double accuracy;
  final bool detectMock;
  final String status;
  final DateTime? startedAt;
  final DateTime? expiresAt;

  const AttendanceSessionModel({
    required this.id,
    required this.classId,
    required this.className,
    required this.teacherId,
    required this.sessionNumber,
    required this.mode,
    required this.radiusMeters,
    required this.durationSeconds,
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.detectMock,
    required this.status,
    this.startedAt,
    this.expiresAt,
  });

  factory AttendanceSessionModel.fromMap(String id, Map<String, dynamic> map) {
    DateTime? readTime(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return AttendanceSessionModel(
      id: id,
      classId: (map['classId'] as String?) ?? '',
      className: (map['className'] as String?) ?? '',
      teacherId: (map['teacherId'] as String?) ?? '',
      sessionNumber: (map['sessionNumber'] as String?) ?? '',
      mode: (map['mode'] as String?) ?? AttendanceMode.punchIn.value,
      radiusMeters: (map['radiusMeters'] as num?)?.toInt() ?? 50,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 120,
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      accuracy: (map['accuracy'] as num?)?.toDouble() ?? 0,
      detectMock: (map['detectMock'] as bool?) ?? true,
      status: (map['status'] as String?) ?? 'active',
      startedAt: readTime(map['startedAt']),
      expiresAt: readTime(map['expiresAt']),
    );
  }
}