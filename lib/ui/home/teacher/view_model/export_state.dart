import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:class_track/model/export_report_model.dart';
import 'package:class_track/model/session_history_model.dart';

sealed class ExportState {}

class ExportLoading extends ExportState {}

class ExportReady extends ExportState {
  final ClassModel classModel;
  final List<SessionHistoryModel> sessions;
  final List<AttendanceRecordModel> records;
  final List<EnrollmentModel> students;

  final ExportFormat format;
  final ExportRange range;
  final bool includeName;
  final bool includeDistance;
  final bool includeScore;
  final bool includeMock;
  final bool isExporting;
  final String? error;

   ExportReady({
    required this.classModel,
    required this.sessions,
    required this.records,
    required this.students,
    this.format = ExportFormat.csv,
    this.range = ExportRange.lastSession,
    this.includeName = true,
    this.includeDistance = true,
    this.includeScore = true,
    this.includeMock = false,
    this.isExporting = false,
    this.error,
  });

  String get rangeLabel {
    switch (range) {
      case ExportRange.lastSession:
        return StringsManager.rangeLastSession;
      case ExportRange.thisMonth:
        return StringsManager.rangeThisMonth;
      case ExportRange.semester:
        return StringsManager.semester;
    }
  }

  ExportReady copyWith({
    ExportFormat? format,
    ExportRange? range,
    bool? includeName,
    bool? includeDistance,
    bool? includeScore,
    bool? includeMock,
    bool? isExporting,
    String? error,
    bool clearError = false,
  }) {
    return ExportReady(
      classModel: classModel,
      sessions: sessions,
      records: records,
      students: students,
      format: format ?? this.format,
      range: range ?? this.range,
      includeName: includeName ?? this.includeName,
      includeDistance: includeDistance ?? this.includeDistance,
      includeScore: includeScore ?? this.includeScore,
      includeMock: includeMock ?? this.includeMock,
      isExporting: isExporting ?? this.isExporting,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class ExportError extends ExportState {
  final String message;

  ExportError(this.message);
}