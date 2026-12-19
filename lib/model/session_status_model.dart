import 'package:cloud_firestore/cloud_firestore.dart';

class SessionStatusModel {
  final String sessionId;
  final String classId;
  final String className;
  final String sessionNumber;
  final String mode;
  final String status;
  final String teacherId;
  final String teacherName;
  final double latitude;
  final double longitude;
  final int radiusMeters;
  final bool detectMock;
  final DateTime? startedAt;
  final DateTime? expiresAt;

  const SessionStatusModel({
    required this.sessionId,
    required this.classId,
    required this.className,
    required this.sessionNumber,
    required this.mode,
    required this.status,
    required this.teacherId,
    required this.teacherName,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.detectMock,
    this.startedAt,
    this.expiresAt,
  });

  /// السيشن مفتوحة لو لسه active ووقت القفل لسه ما عدّاش.
  bool isOpenAt(DateTime now) {
    if (status != 'active') return false;
    final end = expiresAt;
    if (end == null) return false;
    return end.isAfter(now);
  }

  factory SessionStatusModel.fromMap(String classId, Map<String, dynamic> map) {
    DateTime? readTime(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return SessionStatusModel(
      sessionId: (map['sessionId'] as String?) ?? '',
      classId: (map['classId'] as String?) ?? classId,
      className: (map['className'] as String?) ?? '',
      sessionNumber: (map['sessionNumber'] as String?) ?? '',
      mode: (map['mode'] as String?) ?? 'punchIn',
      status: (map['status'] as String?) ?? 'active',
      teacherId: (map['teacherId'] as String?) ?? '',
      teacherName: (map['teacherName'] as String?) ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0,
      radiusMeters: (map['radiusMeters'] as num?)?.toInt() ?? 50,
      detectMock: (map['detectMock'] as bool?) ?? true,
      startedAt: readTime(map['startedAt']),
      expiresAt: readTime(map['expiresAt']),
    );
  }
}