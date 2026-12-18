import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/enrollment_model.dart';
class SessionResultModel {
  final String studentUid;
  final String studentName;
  final String studentId;
  final String status;
  final double? distanceMeters;
  final int? score;
  final int? scoreTotal;

  const SessionResultModel({
    required this.studentUid,
    required this.studentName,
    required this.studentId,
    required this.status,
    this.distanceMeters,
    this.score,
    this.scoreTotal,
  });

  static const String presentStatus = 'present';
  static const String rejectedStatus = 'rejected';
  static const String absentStatus = 'absent';

  bool get isPresent => status == presentStatus;

  bool get isRejected => status == rejectedStatus;

  bool get isAbsent => status == absentStatus;

  int get statusRank {
    if (isPresent) return 0;
    if (isRejected) return 1;
    return 2;
  }

  String get scoreLabel {
    final correct = score;
    final total = scoreTotal;
    if (correct == null || total == null || total == 0) return '—';
    return '$correct/$total';
  }
  static List<SessionResultModel> build({
    required List<AttendanceRecordModel> records,
    required List<EnrollmentModel> students,
  }) {
    final remaining = <String, AttendanceRecordModel>{
      for (final record in records) record.studentUid: record,
    };

    final results = <SessionResultModel>[];
    for (final student in students) {
      final record = remaining.remove(student.studentUid);
      results.add(_row(
        record,
        studentUid: student.studentUid,
        studentName: (record != null && record.studentName.isNotEmpty)
            ? record.studentName
            : student.studentName,
        studentId: (record != null && record.studentId.isNotEmpty)
            ? record.studentId
            : student.studentId,
      ));
    }
    for (final record in remaining.values) {
      results.add(_row(
        record,
        studentUid: record.studentUid,
        studentName: record.studentName,
        studentId: record.studentId,
      ));
    }

    results.sort((left, right) {
      final byStatus = left.statusRank.compareTo(right.statusRank);
      if (byStatus != 0) return byStatus;
      return left.studentName
          .toLowerCase()
          .compareTo(right.studentName.toLowerCase());
    });
    return results;
  }

  static SessionResultModel _row(
      AttendanceRecordModel? record, {
        required String studentUid,
        required String studentName,
        required String studentId,
      }) {
    if (record == null) {
      return SessionResultModel(
        studentUid: studentUid,
        studentName: studentName,
        studentId: studentId,
        status: absentStatus,
      );
    }
    return SessionResultModel(
      studentUid: studentUid,
      studentName: studentName,
      studentId: studentId,
      status: record.status,
      distanceMeters: record.distanceMeters,
      score: record.quizScore,
      scoreTotal: record.quizTotal,
    );
  }
}