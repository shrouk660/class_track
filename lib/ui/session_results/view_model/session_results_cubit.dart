import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/session_result_model.dart';
import 'package:class_track/ui/session_results/view_model/session_results_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SessionResultsArgs {
  const SessionResultsArgs({required this.session});

  final AttendanceSessionModel session;
}

class SessionResultsCubit extends Cubit<SessionResultsState> {
  SessionResultsCubit(
    this.args,
    this._attendanceRepository,
    this._classRepository,
  ) : super(SessionResultsLoading());

  final SessionResultsArgs args;
  final AttendanceRepository _attendanceRepository;
  final ClassRepository _classRepository;

  AttendanceSessionModel get session => args.session;

  Future<void> load() async {
    emit(SessionResultsLoading());
    try {
      final records = await _attendanceRepository.getSessionRecords(
        sessionId: session.id,
        teacherId: session.teacherId,
      );

      final students =
          await _classRepository.getClassEnrollments(session.classId);
      if (isClosed) return;
      emit(SessionResultsReady(
        results: SessionResultModel.build(
          records: records,
          students: students,
        ),
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(SessionResultsError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(SessionResultsError(StringsManager.errorGeneric));
    }
  }

  void selectFilter(int index) {
    final current = state;
    if (current is! SessionResultsReady) return;
    if (index < 0 || index > SessionResultsReady.absentFilter) return;
    if (index == current.filter) return;
    emit(current.copyWith(filter: index));
  }
}