import 'package:class_track/core/remote/network/auth_exception.dart';
import 'package:class_track/core/remote/services/location_service.dart';
import 'package:class_track/core/resources/strings_manager.dart';
import 'package:class_track/core/utils/attendance_rules.dart';
import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/model/session_status_model.dart';
import 'package:class_track/ui/punch_in_screen/view_model/punch_in_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';


class PunchInCubit extends Cubit<PunchInState> {
  PunchInCubit(
      this.session,
      this._attendanceRepository, {
        Future<Position> Function()? locate,
        Future<LocationPermission> Function()? checkPermission,
        Future<LocationPermission> Function()? requestPermission,
        Future<void> Function()? openSettings,
      })  : _locate = locate ?? LocationService.currentPosition,
        _checkPermission = checkPermission ?? Geolocator.checkPermission,
        _requestPermission = requestPermission ?? Geolocator.requestPermission,
        _openSettings = openSettings ?? Geolocator.openAppSettings,
        super(PunchInIdle(session));

  final SessionStatusModel session;
  final AttendanceRepository _attendanceRepository;

  /// GPS and permissions come from outside, so a test injects fakes
  /// and never touches a platform channel.
  final Future<Position> Function() _locate;
  final Future<LocationPermission> Function() _checkPermission;
  final Future<LocationPermission> Function() _requestPermission;
  final Future<void> Function() _openSettings;

  Future<void> punchIn() async {
    emit(PunchInLocating(session));
    try {
      if (!session.isOpenAt(DateTime.now())) {
        emit(PunchInExpired());
        return;
      }

      final existing = await _attendanceRepository.getMyRecord(session.sessionId);
      if (isClosed) return;
      if (existing != null) {
        emit(PunchInAlreadyRecorded(existing));
        return;
      }

      final permission = await _checkPermission();
      if (isClosed) return;
      if (permission == LocationPermission.deniedForever) {
        emit(PunchInPermissionDenied(session, permanent: true));
        return;
      }
      if (permission == LocationPermission.denied) {
        final asked = await _requestPermission();
        if (isClosed) return;
        if (asked == LocationPermission.deniedForever) {
          emit(PunchInPermissionDenied(session, permanent: true));
          return;
        }
        if (asked == LocationPermission.denied) {
          emit(PunchInPermissionDenied(session, permanent: false));
          return;
        }
      }

      final position = await _locate();
      if (isClosed) return;
      final distance = Geolocator.distanceBetween(
        session.latitude,
        session.longitude,
        position.latitude,
        position.longitude,
      );

      final verdict = AttendanceRules.decide(
        distanceMeters: distance,
        accuracy: position.accuracy,
        radiusMeters: session.radiusMeters,
        mockDetected: position.isMocked,
        detectMock: session.detectMock,
      );

      // Weak signal: write nothing. The record is written once, then locked.
      if (verdict == PunchInVerdict.weakSignal) {
        emit(PunchInWeakSignal(position.accuracy, session.radiusMeters));
        return;
      }

      final accepted = verdict == PunchInVerdict.accepted;
      final reason = verdict == PunchInVerdict.mockLocation
          ? StringsManager.mockDetected
          : StringsManager.reasonOutside;

      await _attendanceRepository.savePunchIn(
        session: session,
        position: position,
        distanceMeters: distance,
        accepted: accepted,
        mockLocation: position.isMocked,
      );
      if (isClosed) return;
      emit(accepted
          ? PunchInAccepted(distance)
          : PunchInRejected(
        distance,
        reason,
        mockDetected: verdict == PunchInVerdict.mockLocation,
      ));
    } on AuthException catch (e) {
      if (isClosed) return;
      emit(PunchInFailed(e.message));
    } catch (_) {
      if (isClosed) return;
      emit(PunchInFailed(StringsManager.errorGeneric));
    }
  }

  Future<void> openSettings() async {
    await _openSettings();
  }
}