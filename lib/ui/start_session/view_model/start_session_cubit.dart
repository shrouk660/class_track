import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/data/repositories/session_repository.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/model/class_model.dart';
import 'package:class_track/ui/start_session/view_model/start_session_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/remote/services/location_service.dart';

class StartSessionCubit extends Cubit<StartSessionState> {
  StartSessionCubit(this.classModel, this._sessionRepository)
      : super(StartSessionLoading());

  final ClassModel classModel;
  final SessionRepository _sessionRepository;

  Future<void> init() async {
    emit(StartSessionReady());
    await refreshLocation();
  }
  Future<void> refreshLocation() async {
    final current = state;
    if (current is! StartSessionReady) return;

    emit(current.copyWith(isLocating: true, clearLocationError: true));
    try {
      final position = await LocationService.currentPosition();
      final latest = state;
      if (isClosed || latest is! StartSessionReady) return;
      emit(latest.copyWith(
        isLocating: false,
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
      ));
    } on AuthException catch (e) {
      final latest = state;
      if (isClosed || latest is! StartSessionReady) return;
      emit(latest.copyWith(isLocating: false, locationError: e.message));
    } catch (_) {
      final latest = state;
      if (isClosed || latest is! StartSessionReady) return;
      emit(latest.copyWith(
        isLocating: false,
        locationError: StringsManager.errorLocationUnavailable,
      ));
    }
  }

  void selectMode(AttendanceMode mode) {
    final current = state;
    if (current is! StartSessionReady) return;
    if (current.mode == mode) return;
    emit(current.copyWith(mode: mode, clearError: true));
  }

  void selectRadius(int meters) {
    final current = state;
    if (current is! StartSessionReady) return;
    if (current.radiusMeters == meters) return;
    emit(current.copyWith(radiusMeters: meters));
  }

  void toggleDetectMock(bool value) {
    final current = state;
    if (current is! StartSessionReady) return;
    emit(current.copyWith(detectMock: value));
  }

  Future<void> start() async {
    final current = state;
    if (current is! StartSessionReady || current.isStarting) return;

    if (!current.hasLocation) {
      emit(current.copyWith(locationError: StringsManager.errorLocationUnavailable));
      return;
    }

    emit(current.copyWith(isStarting: true, clearError: true));
    try {
      final session = await _sessionRepository.createAttendanceSession(
        classId: classModel.id,
        className: classModel.name,
        mode: current.mode.value,
        radiusMeters: current.radiusMeters,
        latitude: current.latitude!,
        longitude: current.longitude!,
        accuracy: current.accuracy ?? 0,
        detectMock: current.detectMock,
      );
      if (isClosed) return;
      emit(StartSessionCreated(session));
    } on AuthException catch (e) {
      final latest = state;
      if (isClosed || latest is! StartSessionReady) return;
      emit(latest.copyWith(isStarting: false, errorMessage: e.message));
    } catch (_) {
      final latest = state;
      if (isClosed || latest is! StartSessionReady) return;
      emit(latest.copyWith(
        isStarting: false,
        errorMessage: StringsManager.errorGeneric,
      ));
    }
  }
}