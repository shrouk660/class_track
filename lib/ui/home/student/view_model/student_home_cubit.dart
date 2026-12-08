import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/remote/network/firebas_manager.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/ui/home/student/view_model/student_home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

class StudentHomeCubit extends Cubit<StudentHomeState> {
  StudentHomeCubit() : super(StudentHomeLoading());

  bool _isAllowed(LocationPermission permission) {
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<void> loadUser() async {
    emit(StudentHomeLoading());
    try {
      final user = await FirebaseManager.getCurrentUser();
      if (user == null) {
        if (isClosed) return;
        emit(StudentHomeError(StringsManager.errorGeneric));
        return;
      }
      final permission = await Geolocator.checkPermission();
      if (isClosed) return;
      emit(StudentHomeSuccess(
        user: user,
        locationAllowed: _isAllowed(permission),
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(StudentHomeError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(StudentHomeError(StringsManager.errorGeneric));
    }
  }

  Future<void> requestLocation() async {
    final current = state;
    if (current is! StudentHomeSuccess) return;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      } else if (permission == LocationPermission.deniedForever) {
        // The system dialog won't show again: send the user to app settings.
        await Geolocator.openAppSettings();
        return;
      }
      if (isClosed) return;
      emit(StudentHomeSuccess(
        user: current.user,
        locationAllowed: _isAllowed(permission),
      ));
    } catch (_) {
      if (isClosed) return;
      emit(StudentHomeError(StringsManager.errorLocationUnavailable));
    }
  }

  Future<void> logout() async {
    try {
      await FirebaseManager.logout();
      if (isClosed) return;
      emit(StudentHomeLoggedOut());
    } catch (_) {
      if (isClosed) return;
      emit(StudentHomeError(StringsManager.errorGeneric));
    }
  }
}