import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/auth/view_model/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/remote/network/auth_exception.dart';
import '../../../core/remote/network/firebas_manager.dart';


class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());

  Future<void> login(String id, String password) async {
    emit(AuthLoading());
    try {
      final user = await FirebaseManager.login(id: id, password: password);
      if (isClosed) return;
      emit(AuthSuccess(user));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(AuthError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(AuthError(StringsManager.errorGeneric));
    }
  }

  Future<void> activate({
    required String name,
    required String id,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      final user = await FirebaseManager.activate(
        name: name,
        id: id,
        email: email,
        password: password,
      );
      if (isClosed) return;
      emit(AuthSuccess(user));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(AuthError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(AuthError(StringsManager.errorGeneric));
    }
  }

  Future<void> sendResetLink(String id) async {
    emit(AuthLoading());
    try {
      await FirebaseManager.sendResetLink(id);
      if (isClosed) return;
      emit(AuthResetEmailSent());
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(AuthError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(AuthError(StringsManager.errorGeneric));
    }
  }
}