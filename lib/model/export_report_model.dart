import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/enrollment_model.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:class_track/model/session_result_model.dart';

/// الصيغة اللي هيطلع بيها التقرير.
enum ExportFormat { csv, pdf }

/// المدى: آخر سيشن، الشهر الحالي، أو كل سيشنز الكلاس.
enum ExportRange { lastSession, thisMonth, semester }

/// سطر واحد في التقرير: طالب في سيشن. نفس السطر اللي في Session results
/// بالظبط، لأن التقرير بيتبني من نفس الموديل.
class ExportRow {
  final String sessionNumber;
  final String dateLabel;
  final String studentName;
  final String studentId;
  final String status;
  final double? distanceMeters;
  final int? score;
  final int? scoreTotal;
  final bool mockLocation;

  const ExportRow({
    required this.sessionNumber,
    required this.dateLabel,
    required this.studentName,
    required this.studentId,
    required this.status,
    this.distanceMeters,
    this.score,
    this.scoreTotal,
    this.mockLocation = false,
  });

  /// المسافة بأمتار صحيحة. السجل اللي مالوش مسافة (الغايب) بيرجع فاضي.
  String get distanceLabel =>
      distanceMeters == null ? '' : distanceMeters!.round().toString();

  /// الدرجة بالشكل 4/5. الغايب واللي مالوش درجة بيرجع فاضي.
  String get scoreLabel {
    final correct = score;
    final total = scoreTotal;
    if (correct == null || total == null || total == 0) return '';
    return '$correct/$total';
  }
}

/// سيشن واحدة في التقرير: أرقامها زي ما History بتعرضها، وسطور طلابها.
class ExportSection {
  final SessionHistoryModel history;
  final List<ExportRow> rows;

  const ExportSection({required this.history, required this.rows});

  AttendanceSessionModel get session => history.session;

  /// نفس رقم History بالظبط: الحاضر من المنضمين وقت السيشن.
  String get ratioLabel => history.ratioLabel;
}

/// بيبني سطور التقرير من نفس البيانات اللي History بتحسب بيها.
class ExportReportModel {
  /// المدى بيتفلتر على السيشنز اللي خلصت بس، زي History.
  /// الطالب اللي انضم بعد السيشن مش بيظهر غايب فيها، لأن السطور بتتبني
  /// من الطلاب اللي كانوا منضمين وقت بدايتها.
  static List<ExportSection> build({
    required List<SessionHistoryModel> sessions,
    required List<AttendanceRecordModel> records,
    required List<EnrollmentModel> students,
    required ExportRange range,
    required DateTime now,
  }) {
    final bySession = <String, List<AttendanceRecordModel>>{};
    for (final record in records) {
      bySession.putIfAbsent(record.sessionId, () => []).add(record);
    }

    final selected = _select(sessions: sessions, range: range, now: now);
    final sections = <ExportSection>[];
    for (final history in selected) {
      final session = history.session;
      final sessionRecords =
          bySession[session.id] ?? const <AttendanceRecordModel>[];
      final mockByStudent = <String, bool>{
        for (final record in sessionRecords)
          if (record.mockLocation == true) record.studentUid: true,
      };
      final enrolled = students
          .where((student) =>
          SessionHistoryModel.isEnrolledAt(student, session.startedAt))
          .toList();
      final resultRows = SessionResultModel.build(
        records: sessionRecords,
        students: enrolled,
      );
      sections.add(ExportSection(
        history: history,
        rows: [
          for (final result in resultRows)
            ExportRow(
              sessionNumber: session.sessionNumber,
              dateLabel: history.dateLabel,
              studentName: result.studentName,
              studentId: result.studentId,
              status: result.status,
              distanceMeters: result.distanceMeters,
              score: result.score,
              scoreTotal: result.scoreTotal,
              mockLocation: mockByStudent[result.studentUid] ?? false,
            ),
        ],
      ));
    }
    return sections;
  }

  static List<SessionHistoryModel> _select({
    required List<SessionHistoryModel> sessions,
    required ExportRange range,
    required DateTime now,
  }) {
    switch (range) {
      case ExportRange.lastSession:
      // الأحدث الأول في History، فأول سطر هو آخر سيشن.
        return sessions.isEmpty ? const [] : [sessions.first];
      case ExportRange.thisMonth:
        return [
          for (final history in sessions)
            if (_inMonth(history.session.startedAt, now)) history,
        ];
      case ExportRange.semester:
        return sessions;
    }
  }

  static bool _inMonth(DateTime? at, DateTime now) {
    if (at == null) return false;
    return at.year == now.year && at.month == now.month;
  }
}