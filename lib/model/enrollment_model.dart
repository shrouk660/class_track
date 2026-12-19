import 'package:cloud_firestore/cloud_firestore.dart';

class EnrollmentModel {
  final String id;
  final String classId;
  final String studentUid;
  final String studentName;
  final String studentId;
  final DateTime? joinedAt;

  const EnrollmentModel({
    required this.id,
    required this.classId,
    required this.studentUid,
    required this.studentName,
    required this.studentId,
    this.joinedAt,
  });

  factory EnrollmentModel.fromMap(String id, Map<String, dynamic> map) {
    DateTime? readTime(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    return EnrollmentModel(
      id: id,
      classId: (map['classId'] as String?) ?? '',
      studentUid: (map['studentUid'] as String?) ?? '',
      studentName: (map['studentName'] as String?) ?? '',
      studentId: (map['studentId'] as String?) ?? '',
      joinedAt: readTime(map['joinedAt']),
    );
  }
}