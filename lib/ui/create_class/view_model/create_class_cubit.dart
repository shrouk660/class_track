import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/core/utils/join_code.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/ui/create_class/view_model/creat_class_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreateClassCubit extends Cubit<CreateClassState> {
  CreateClassCubit(this._classRepository)
      : super(CreateClassEditing(joinCode: generateJoinCode()));

  final ClassRepository _classRepository;

  void regenerateCode() {
    final current = state;
    if (current is! CreateClassEditing) return;
    emit(current.copyWith(
      joinCode: generateJoinCode(),
      clearError: true,
    ));
  }

  Future<void> create({
    required String name,
    required String semester,
  }) async {
    final current = state;
    if (current is! CreateClassEditing || current.isSubmitting) return;

    emit(current.copyWith(isSubmitting: true, clearError: true));
    try {
      final created = await _classRepository.createClass(
        name: name,
        semester: semester,
        joinCode: current.joinCode,
      );
      if (isClosed) return;
      emit(CreateClassCreated(created));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(current.copyWith(isSubmitting: false, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      emit(current.copyWith(
        isSubmitting: false,
        errorMessage: StringsManager.errorGeneric,
      ));
    }
  }
}