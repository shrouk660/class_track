import 'package:cloud_firestore/cloud_firestore.dart';

class ClassModel {
  final String id;
  final String name;
  final String semester;
  final String joinCode;
  final String teacherId;
  final int studentCount;
  final DateTime? createdAt;

  const ClassModel({
    required this.id,
    required this.name,
    required this.semester,
    required this.joinCode,
    required this.teacherId,
    this.studentCount = 0,
    this.createdAt,
  });

  factory ClassModel.fromMap(String id, Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime? createdAt;
    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    }

    return ClassModel(
      id: id,
      name: (map['name'] as String?) ?? '',
      semester: (map['semester'] as String?) ?? '',
      joinCode: (map['joinCode'] as String?) ?? '',
      teacherId: (map['teacherId'] as String?) ?? '',
      studentCount: (map['studentCount'] as num?)?.toInt() ?? 0,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'semester': semester,
    'joinCode': joinCode,
    'teacherId': teacherId,
    'studentCount': studentCount,
    'createdAt': createdAt != null
        ? Timestamp.fromDate(createdAt!)
        : FieldValue.serverTimestamp(),
  };
}
