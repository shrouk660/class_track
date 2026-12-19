import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/session_status_model.dart';

sealed class PunchInState {}

class PunchInIdle extends PunchInState {
  final SessionStatusModel session;

  PunchInIdle(this.session);
}

class PunchInLocating extends PunchInState {
  final SessionStatusModel session;

  PunchInLocating(this.session);
}

class PunchInPermissionDenied extends PunchInState {
  final SessionStatusModel session;
  final bool permanent;

  PunchInPermissionDenied(this.session, {required this.permanent});
}

class PunchInAccepted extends PunchInState {
  final double distanceMeters;

  PunchInAccepted(this.distanceMeters);
}

class PunchInRejected extends PunchInState {
  final double distanceMeters;
  final String reason;

  final bool mockDetected;

  PunchInRejected(this.distanceMeters, this.reason, {this.mockDetected = false});
}

class PunchInExpired extends PunchInState {}

class PunchInAlreadyRecorded extends PunchInState {
  final AttendanceRecordModel record;

  PunchInAlreadyRecorded(this.record);
}

class PunchInFailed extends PunchInState {
  final String message;

  PunchInFailed(this.message);
}
class PunchInWeakSignal extends PunchInState {
  final double accuracyMeters;
  final int radiusMeters;

  PunchInWeakSignal(this.accuracyMeters, this.radiusMeters);
}