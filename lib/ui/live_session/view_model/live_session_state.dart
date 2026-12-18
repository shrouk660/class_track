import 'package:class_track/model/attendance_record_model.dart';

class LiveSessionState {
  final int remainingSeconds;
  final bool hasEnded;
  final List<AttendanceRecordModel> records;
  final bool isLoadingRecords;
  final String? recordsError;

  const LiveSessionState({
    required this.remainingSeconds,
    this.hasEnded = false,
    this.records = const [],
    this.isLoadingRecords = true,
    this.recordsError,
  });

  int get presentCount => records.where((record) => record.isPresent).length;

  int get rejectedCount => records.where((record) => record.isRejected).length;

  int absentCount(int studentsCount) {
    final absent = studentsCount - presentCount - rejectedCount;
    return absent < 0 ? 0 : absent;
  }

  LiveSessionState copyWith({
    int? remainingSeconds,
    bool? hasEnded,
    List<AttendanceRecordModel>? records,
    bool? isLoadingRecords,
    String? recordsError,
    bool clearRecordsError = false,
  }) {
    return LiveSessionState(
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      hasEnded: hasEnded ?? this.hasEnded,
      records: records ?? this.records,
      isLoadingRecords: isLoadingRecords ?? this.isLoadingRecords,
      recordsError: clearRecordsError ? null : (recordsError ?? this.recordsError),
    );
  }
}