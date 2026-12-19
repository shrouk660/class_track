import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/model/student_attendance_model.dart';
import 'package:class_track/ui/home/student/view_model/student_history_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StudentHistoryCubit extends Cubit<StudentHistoryState> {
  StudentHistoryCubit(this._attendanceRepository, this._classRepository)
      : super(StudentHistoryLoading());

  final AttendanceRepository _attendanceRepository;
  final ClassRepository _classRepository;

  Future<void> load() async {
    emit(StudentHistoryLoading());
    try {
      final records = await _attendanceRepository.getMyRecords();
      if (isClosed) return;
      final names = <String, String>{};
      final rows = <StudentAttendanceModel>[];
      for (final record in records) {
        var name = names[record.classId];
        if (name == null) {
          final classModel = await _classRepository.getClass(record.classId);
          name = classModel?.name ?? '';
          names[record.classId] = name;
        }
        rows.add(StudentAttendanceModel(
          sessionId: record.sessionId,
          classId: record.classId,
          className: name,
          status: record.status,
          distanceMeters: record.distanceMeters,
          checkedInAt: record.checkedInAt,
          quizScore: record.quizScore,
          quizTotal: record.quizTotal,
        ));
      }
      rows.sort((a, b) {
        final left = a.checkedInAt;
        final right = b.checkedInAt;
        if (left == null && right == null) return 0;
        if (left == null) return 1;
        if (right == null) return -1;
        return right.compareTo(left);
      });
      if (isClosed) return;
      emit(StudentHistoryReady(rows));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(StudentHistoryError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(StudentHistoryError(StringsManager.errorGeneric));
    }
  }
}