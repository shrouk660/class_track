import 'dart:async';

import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/auth_repository.dart';
import 'package:class_track/data/repositories/class_repository.dart';
import 'package:class_track/data/repositories/session_repository.dart';
import 'package:class_track/model/student_class_model.dart';
import 'package:class_track/ui/home/student/view_model/student_home_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

class StudentHomeCubit extends Cubit<StudentHomeState> {
  StudentHomeCubit(
      this._authRepository,
      this._classRepository,
      this._sessionRepository,
      ) : super(StudentHomeLoading()) {
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
  }

  Timer? _timer;
  Future<void> refresh() async {
    if (state is! StudentHomeSuccess) return;
    try {
      final classes = await _loadClasses();
      if (isClosed) return;
      final latest = state;
      if (latest is! StudentHomeSuccess) return;
      emit(latest.copyWith(classes: classes));
    } catch (_) {
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  final AuthRepository _authRepository;
  final ClassRepository _classRepository;
  final SessionRepository _sessionRepository;

  bool _isAllowed(LocationPermission permission) {
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<void> loadUser() async {
    emit(StudentHomeLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user == null) {
        if (isClosed) return;
        emit(StudentHomeError(StringsManager.errorGeneric));
        return;
      }
      final permission = await Geolocator.checkPermission();
      final classes = await _loadClasses();
      if (isClosed) return;
      emit(StudentHomeSuccess(
        user: user,
        locationAllowed: _isAllowed(permission),
        classes: classes,
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(StudentHomeError(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(StudentHomeError(StringsManager.errorGeneric));
    }
  }
  Future<List<StudentClassModel>> _loadClasses() async {
    final enrollments = await _classRepository.getMyEnrollments();
    final now = DateTime.now();
    final classes = <StudentClassModel>[];
    for (final enrollment in enrollments) {
      final classModel = await _classRepository.getClass(enrollment.classId);
      if (classModel == null) continue;
      final status =
          await _sessionRepository.getOpenSessionStatus(classModel.id);
      classes.add(StudentClassModel(
        classModel: classModel,
        openSession: status != null && status.isOpenAt(now) ? status : null,
      ));
    }
    classes.sort((a, b) => a.classModel.name.compareTo(b.classModel.name));
    return classes;
  }

  Future<void> requestLocation() async {
    final current = state;
    if (current is! StudentHomeSuccess) return;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      } else if (permission == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
        return;
      }
      if (isClosed) return;
      emit(current.copyWith(locationAllowed: _isAllowed(permission)));
    } catch (_) {
      if (isClosed) return;
      emit(StudentHomeError(StringsManager.errorLocationUnavailable));
    }
  }

  Future<void> logout() async {
    try {
      await _authRepository.logout();
      if (isClosed) return;
      emit(StudentHomeLoggedOut());
    } catch (_) {
      if (isClosed) return;
      emit(StudentHomeError(StringsManager.errorGeneric));
    }
  }
}