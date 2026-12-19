import 'package:class_track/model/student_attendance_model.dart';

sealed class StudentHistoryState {}

class StudentHistoryLoading extends StudentHistoryState {}

class StudentHistoryReady extends StudentHistoryState {
  final List<StudentAttendanceModel> records;

   StudentHistoryReady(this.records);

  bool get hasRecords => records.isNotEmpty;

  int get attendedCount =>
      records.where((record) => record.isPresent).length;

  int get rejectedCount =>
      records.where((record) => record.isRejected).length;


  int get attendancePercent {
    if (records.isEmpty) return 0;
    return (attendedCount / records.length * 100).round();
  }
}

class StudentHistoryError extends StudentHistoryState {
  final String message;

  StudentHistoryError(this.message);
}