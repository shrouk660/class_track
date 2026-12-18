
import 'dart:convert';

import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/core/utils/report_export_service.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/data/repositories/session_repository.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/model/export_report_model.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:class_track/ui/home/teacher/view_model/export_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExportSheetArgs {
  const ExportSheetArgs({required this.classModel});

  final ClassModel classModel;
}

class ExportCubit extends Cubit<ExportState> {
  ExportCubit(
    this.args,
    this._sessionRepository,
    this._attendanceRepository,
    this._classRepository,
  ) : super(ExportLoading());

  final ExportSheetArgs args;
  final SessionRepository _sessionRepository;
  final AttendanceRepository _attendanceRepository;
  final ClassRepository _classRepository;

  Future<void> load() async {
    emit(ExportLoading());
    try {
      final sessions =
          await _sessionRepository.getClassSessions(args.classModel.id);
      final records =
          await _attendanceRepository.getClassRecords(args.classModel.id);
      final students =
          await _classRepository.getClassEnrollments(args.classModel.id);
      if (isClosed) return;
      emit(ExportReady(
        classModel: args.classModel,
        sessions: SessionHistoryModel.build(
          sessions: sessions,
          records: records,
          students: students,
          now: DateTime.now(),
        ),
        records: records,
        students: students,
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(ExportError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(ExportError(StringsManager.errorGeneric));
    }
  }

  void selectFormat(ExportFormat format) {
    final current = state;
    if (current is! ExportReady || current.isExporting) return;
    if (current.format == format) return;
    emit(current.copyWith(format: format, clearError: true));
  }

  void selectRange(ExportRange range) {
    final current = state;
    if (current is! ExportReady || current.isExporting) return;
    if (current.range == range) return;
    emit(current.copyWith(range: range, clearError: true));
  }

  void setColumns({
    bool? name,
    bool? distance,
    bool? score,
    bool? mock,
  }) {
    final current = state;
    if (current is! ExportReady || current.isExporting) return;
    emit(current.copyWith(
      includeName: name,
      includeDistance: distance,
      includeScore: score,
      includeMock: mock,
      clearError: true,
    ));
  }

  Future<void> export() async {
    final current = state;
    if (current is! ExportReady || current.isExporting) return;

    final sections = ExportReportModel.build(
      sessions: current.sessions,
      records: current.records,
      students: current.students,
      range: current.range,
      now: DateTime.now(),
    );
    if (sections.isEmpty) {
      emit(current.copyWith(error: StringsManager.exportNoSessions));
      return;
    }

    emit(current.copyWith(isExporting: true, clearError: true));
    final columns = ReportExportService.columns(
      includeName: current.includeName,
      includeDistance: current.includeDistance,
      includeScore: current.includeScore,
      includeMock: current.includeMock,
    );
    final fileName = _fileName(current.format, current.range, sections);
    try {
      if (current.format == ExportFormat.csv) {
        final csv = ReportExportService.buildCsv(
          sections: sections,
          columns: columns,
        );
        await ReportExportService.shareFile(
          fileName: fileName,
          mimeType: 'text/csv',
          bytes: utf8.encode(csv),
        );
      } else {
        final now = DateTime.now();
        final pdf = await ReportExportService.buildPdf(
          className: current.classModel.name,
          subtitle: current.classModel.semester,
          rangeLabel: current.rangeLabel,
          generatedLabel:
          '${StringsManager.colDate}: ${_dateLabel(now)}',
          basisLabel: StringsManager.attendanceRateBasis,
          sections: sections,
          columns: columns,
        );
        await ReportExportService.shareFile(
          fileName: fileName,
          mimeType: 'application/pdf',
          bytes: pdf,
        );
      }
      if (isClosed) return;
      final latest = state;
      if (latest is ExportReady) {
        emit(latest.copyWith(isExporting: false, clearError: true));
      }
    } on AuthException catch (e) {
      if (isClosed) return;
      final latest = state;
      if (latest is ExportReady) {
        emit(latest.copyWith(isExporting: false, error: e.message));
      }
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is ExportReady) {
        emit(latest.copyWith(
          isExporting: false,
          error: StringsManager.errorGeneric,
        ));
      }
    }
  }
  static String _fileName(
      ExportFormat format,
      ExportRange range,
      List<ExportSection> sections,
      ) {
    final extension = format == ExportFormat.csv ? 'csv' : 'pdf';
    final now = DateTime.now();
    final month = now.month.toString().padLeft(2, '0');
    switch (range) {
      case ExportRange.lastSession:
        final number =
        sections.isEmpty ? 'session' : sections.first.session.sessionNumber;
        return 'attendance_$number.$extension';
      case ExportRange.thisMonth:
        return 'attendance_${now.year}-$month.$extension';
      case ExportRange.semester:
        return 'attendance_semester_${now.year}.$extension';
    }
  }

  static String _dateLabel(DateTime at) {
    final day = at.day.toString().padLeft(2, '0');
    final month = at.month.toString().padLeft(2, '0');
    return '$day/$month/${at.year}';
  }
}