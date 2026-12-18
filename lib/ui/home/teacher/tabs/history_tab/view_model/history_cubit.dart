import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/auth_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/data/repositories/session_repository.dart';
import 'package:class_track/model/session_history_model.dart';
import 'package:class_track/ui/home/teacher/tabs/history_tab/view_model/history_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(
    this._authRepository,
    this._classRepository,
    this._sessionRepository,
    this._attendanceRepository,
  ) : super(HistoryLoading());

  final AuthRepository _authRepository;
  final ClassRepository _classRepository;
  final SessionRepository _sessionRepository;
  final AttendanceRepository _attendanceRepository;

  Future<void> load() async {
    emit(HistoryLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user == null) {
        if (isClosed) return;
        emit(HistoryError(StringsManager.errorGeneric));
        return;
      }
      final classes = await _classRepository.getTeacherClasses(user.uid);
      if (isClosed) return;
      if (classes.isEmpty) {
        emit(HistoryReady(classes: []));
        return;
      }
      emit(HistoryReady(classes: classes, isLoadingSessions: true));
      await _loadSessions(0);
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(HistoryError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(HistoryError(StringsManager.errorGeneric));
    }
  }

  Future<void> selectClass(int index) async {
    final current = state;
    if (current is! HistoryReady) return;
    if (index == current.selectedIndex) return;
    if (index < 0 || index >= current.classes.length) return;
    emit(current.copyWith(
      selectedIndex: index,
      sessions: const [],
      isLoadingSessions: true,
    ));
    await _loadSessions(index);
  }

  Future<void> refresh() async {
    final current = state;
    if (current is! HistoryReady) {
      await load();
      return;
    }
    await _loadSessions(current.selectedIndex);
  }

  Future<void> _loadSessions(int index) async {
    final current = state;
    if (current is! HistoryReady) return;
    final classModel = current.classes[index];
    try {
      final sessions = await _sessionRepository.getClassSessions(classModel.id);
      final records = await _attendanceRepository.getClassRecords(classModel.id);
      final students = await _classRepository.getClassEnrollments(classModel.id);
      if (isClosed) return;
      final latest = state;
      if (latest is! HistoryReady || latest.selectedIndex != index) return;
      emit(latest.copyWith(
        sessions: SessionHistoryModel.build(
          sessions: sessions,
          records: records,
          students: students,
          now: DateTime.now(),
        ),
        isLoadingSessions: false,
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(HistoryError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(HistoryError(StringsManager.errorGeneric));
    }
  }
}