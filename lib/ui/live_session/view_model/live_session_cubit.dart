import 'dart:async';

import 'package:class_track/data/repositories/attendance_repository.dart';
import 'package:class_track/data/repositories/quiz_repository.dart';
import 'package:class_track/model/attendance_record_model.dart';
import 'package:class_track/model/attendance_session_model.dart';
import 'package:class_track/ui/live_session/view_model/live_session_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LiveSessionArgs {
  const LiveSessionArgs({
    required this.session,
    required this.studentsCount,
  });

  final AttendanceSessionModel session;
  final int studentsCount;
}

class LiveSessionCubit extends Cubit<LiveSessionState> {
  LiveSessionCubit(
    this.args,
    this._attendanceRepository,
    this._quizRepository,
  ) : super(const LiveSessionState(remainingSeconds: 0));

  final LiveSessionArgs args;
  final AttendanceRepository _attendanceRepository;
  final QuizRepository _quizRepository;

  Timer? _timer;
  StreamSubscription<List<AttendanceRecordModel>>? _recordsSub;

  AttendanceSessionModel get session => args.session;

  int get studentsCount => args.studentsCount;

  void start() {
    _tick();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _listenToRecords();
  }

  void _tick() {
    if (isClosed) return;
    final remaining = _remainingSeconds();
    emit(state.copyWith(
      remainingSeconds: remaining,
      hasEnded: remaining == 0,
    ));
    if (remaining == 0) {
      _timer?.cancel();
      _timer = null;
    }
  }

  int _remainingSeconds() {
    final expiresAt = session.expiresAt;
    if (expiresAt == null) return 0;
    final seconds = expiresAt.difference(DateTime.now()).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  void _listenToRecords() {
    _recordsSub?.cancel();
    _recordsSub = _attendanceRepository.attendanceRecordsStream(
      sessionId: session.id,
      teacherId: session.teacherId,
    ).listen(
          (records) {
        if (isClosed) return;
        emit(state.copyWith(
          records: records,
          isLoadingRecords: false,
          clearRecordsError: true,
        ));
        unawaited(_quizRepository.scoreQuizAnswers(
          sessionId: session.id,
          records: records,
        ));
      },
      onError: (Object error) {
        if (isClosed) return;
        emit(state.copyWith(
          isLoadingRecords: false,
          recordsError: _attendanceRepository.messageFor(error),
        ));
      },
    );
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    await _recordsSub?.cancel();
    return super.close();
  }
}