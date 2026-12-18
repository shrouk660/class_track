import 'package:class_track/model/attendance_session_model.dart';

sealed class StartSessionState {}

class StartSessionLoading extends StartSessionState {}

class StartSessionReady extends StartSessionState {
  final AttendanceMode mode;
  final int radiusMeters;
  final bool detectMock;
  final double? latitude;
  final double? longitude;
  final double? accuracy;
  final bool isLocating;
  final bool isStarting;
  final String? locationError;
  final String? errorMessage;

  StartSessionReady({
    this.mode = AttendanceMode.punchIn,
    this.radiusMeters = 50,
    this.detectMock = true,
    this.latitude,
    this.longitude,
    this.accuracy,
    this.isLocating = false,
    this.isStarting = false,
    this.locationError,
    this.errorMessage,
  });

  bool get hasLocation => latitude != null && longitude != null;

  StartSessionReady copyWith({
    AttendanceMode? mode,
    int? radiusMeters,
    bool? detectMock,
    double? latitude,
    double? longitude,
    double? accuracy,
    bool? isLocating,
    bool? isStarting,
    String? locationError,
    String? errorMessage,
    bool clearLocationError = false,
    bool clearError = false,
  }) {
    return StartSessionReady(
      mode: mode ?? this.mode,
      radiusMeters: radiusMeters ?? this.radiusMeters,
      detectMock: detectMock ?? this.detectMock,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      accuracy: accuracy ?? this.accuracy,
      isLocating: isLocating ?? this.isLocating,
      isStarting: isStarting ?? this.isStarting,
      locationError:
      clearLocationError ? null : (locationError ?? this.locationError),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class StartSessionCreated extends StartSessionState {
  final AttendanceSessionModel session;

  StartSessionCreated(this.session);
}