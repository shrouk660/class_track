import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/auth_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/ui/home/teacher/tabs/home_tab/view_model/teacher_home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TeacherHomeCubit extends Cubit<TeacherHomeState> {
  TeacherHomeCubit(this._authRepository, this._classRepository)
      : super(TeacherHomeLoading());

  final AuthRepository _authRepository;
  final ClassRepository _classRepository;

  Future<void> loadHome() async {
    emit(TeacherHomeLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user == null) {
        if (isClosed) return;
        emit(TeacherHomeError(StringsManager.errorGeneric));
        return;
      }

      final classes = await _classRepository.getTeacherClasses(user.uid);
      if (isClosed) return;
      emit(TeacherHomeSuccess(user: user, classes: classes));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(TeacherHomeError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(TeacherHomeError(StringsManager.errorGeneric));
    }
  }
  Future<void> logout() async {
    try {
      await _authRepository.logout();
      if (isClosed) return;
      emit(TeacherHomeLoggedOut());
    } catch (_) {
      if (isClosed) return;
      emit(TeacherHomeError(StringsManager.errorGeneric));
    }
  }
}
