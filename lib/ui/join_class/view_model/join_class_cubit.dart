import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/ui/join_class/view_model/join_class_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class JoinClassCubit extends Cubit<JoinClassState> {
  JoinClassCubit(this._classRepository) : super(JoinClassEditing());

  final ClassRepository _classRepository;

  static const int codeLength = 6;

  void onCodeChanged(String value) {
    final current = state;
    if (current is! JoinClassEditing) return;
    final code = value.trim().toUpperCase();
    emit(current.copyWith(
      code: code,
      isLookingUp: false,
      clearPreview: code != (current.preview?.code ?? ''),
      clearError: true,
    ));
  }
  Future<void> lookUp() async {
    final current = state;
    if (current is! JoinClassEditing || !current.canLookUp) return;
    emit(current.copyWith(
      isLookingUp: true,
      clearPreview: true,
      clearError: true,
    ));
    try {
      final preview = await _classRepository.findClassByCode(current.code);
      if (isClosed) return;
      final latest = state;
      if (latest is! JoinClassEditing) return;
      if (preview == null) {
        emit(latest.copyWith(
          isLookingUp: false,
          errorMessage: StringsManager.errorInvalidClassCode,
        ));
        return;
      }
      emit(latest.copyWith(isLookingUp: false, preview: preview));
    } on AuthException catch (e) {
      if (isClosed) return;
      final latest = state;
      if (latest is! JoinClassEditing) return;
      emit(latest.copyWith(isLookingUp: false, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is! JoinClassEditing) return;
      emit(latest.copyWith(
        isLookingUp: false,
        errorMessage: StringsManager.errorGeneric,
      ));
    }
  }

  Future<void> join() async {
    final current = state;
    if (current is! JoinClassEditing || !current.canJoin) return;
    final preview = current.preview!;
    emit(current.copyWith(isJoining: true, clearError: true));
    try {
      await _classRepository.joinClass(preview);
      if (isClosed) return;
      emit(JoinClassJoined(preview));
    } on AuthException catch (e) {
      if (isClosed) return;
      final latest = state;
      if (latest is! JoinClassEditing) return;
      emit(latest.copyWith(isJoining: false, errorMessage: e.message));
    } catch (_) {
      if (isClosed) return;
      final latest = state;
      if (latest is! JoinClassEditing) return;
      emit(latest.copyWith(
        isJoining: false,
        errorMessage: StringsManager.errorGeneric,
      ));
    }
  }
}