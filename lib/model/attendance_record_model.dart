import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecordModel {
  final String id;
  final String sessionId;
  final String classId;
  final String teacherId;
  final String studentUid;
  final String studentName;
  final String studentId;
  final String status;
  final double distanceMeters;
  final DateTime? checkedInAt;
  final int? quizScore;
  final int? quizTotal;
  final bool? mockLocation;

  /// إجابات الطالب في الكويز: رقم السؤال -> رقم الاختيار.
  /// مش فيها الإجابة الصح، والدرجة بتتحسب على جهاز المدرس.
  final Map<String, int>? answers;

  const AttendanceRecordModel({
    required this.id,
    required this.sessionId,
    required this.classId,
    required this.teacherId,
    required this.studentUid,
    required this.studentName,
    required this.studentId,
    required this.status,
    required this.distanceMeters,
    this.checkedInAt,
    this.quizScore,
    this.quizTotal,
    this.mockLocation,
    this.answers,
  });

  bool get isPresent => status == 'present';

  bool get isRejected => status == 'rejected';

  factory AttendanceRecordModel.fromMap(String id, Map<String, dynamic> map) {
    DateTime? readTime(Object? value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      return null;
    }

    final rawAnswers = map['answers'];
    Map<String, int>? answers;
    if (rawAnswers is Map) {
      answers = {
        for (final entry in rawAnswers.entries)
          entry.key.toString(): (entry.value as num?)?.toInt() ?? -1,
      };
    }

    return AttendanceRecordModel(
      id: id,
      sessionId: (map['sessionId'] as String?) ?? '',
      classId: (map['classId'] as String?) ?? '',
      teacherId: (map['teacherId'] as String?) ?? '',
      studentUid: (map['studentUid'] as String?) ?? '',
      studentName: (map['studentName'] as String?) ?? '',
      studentId: (map['studentId'] as String?) ?? '',
      status: (map['status'] as String?) ?? 'present',
      distanceMeters: (map['distanceMeters'] as num?)?.toDouble() ?? 0,
      checkedInAt: readTime(map['checkedInAt']),
      quizScore: (map['quizScore'] as num?)?.toInt(),
      quizTotal: (map['quizTotal'] as num?)?.toInt(),
      mockLocation: map['mockLocation'] as bool?,
      answers: answers,
    );
  }
}