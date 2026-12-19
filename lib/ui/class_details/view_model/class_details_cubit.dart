import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/data/repositories/session_repository.dart';
import 'package:class_track/ui/class_details/view_model/class_details_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ClassDetailsCubit extends Cubit<ClassDetailsState> {
  ClassDetailsCubit(
    this.classId,
    this._classRepository,
    this._sessionRepository,
  ) : super(ClassDetailsLoading());

  final String classId;
  final ClassRepository _classRepository;
  final SessionRepository _sessionRepository;

  Future<void> load() async {
    emit(ClassDetailsLoading());
    try {
      final classModel = await _classRepository.getClass(classId);
      if (classModel == null) {
        if (isClosed) return;
        emit(ClassDetailsError(StringsManager.errorGeneric));
        return;
      }

      final students = await _classRepository.getClassEnrollments(classId);
      final sessionsCount =
          await _sessionRepository.getClassSessionsCount(classId);

      if (isClosed) return;
      emit(ClassDetailsSuccess(
        classModel: classModel,
        students: students,
        sessionsCount: sessionsCount,
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(ClassDetailsError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(ClassDetailsError(StringsManager.errorGeneric));
    }
  }

  void selectTab(int index) {
    final current = state;
    if (current is! ClassDetailsSuccess) return;
    if (current.selectedTab == index) return;
    emit(current.copyWith(selectedTab: index));
  }
}